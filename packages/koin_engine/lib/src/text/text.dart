/// Port of `text.py`: normalisation, sender IDs and dates.
library;

import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'py.dart';
import 'unicode_digits.g.dart';

const maxBody = 16 * 1024; // real SMS are < 2 KB; refuse pathological input

/// NFKC (folds SBI's styled 𝗌𝗉𝖾𝗇𝗍 into 'spent'), Indic digits -> ASCII, collapse whitespace.
String normalize(String? body) {
  var s = unorm.nfkc(body ?? '');
  s = s.replaceAll(String.fromCharCode(0xA0), ' '); // no-break space
  if (!pyIsAscii(s)) {
    final b = StringBuffer();
    for (final r in s.runes) {
      b.write(
        r > 127
            ? (_digit(r) ?? String.fromCharCode(r))
            : String.fromCharCode(r),
      );
    }
    s = b.toString().replaceAll('।', '. ');
  }
  return collapseWs(s);
}

String? _digit(int cp) {
  for (final z in unicodeDigitZeros) {
    if (cp >= z && cp <= z + 9) return '${cp - z}';
  }
  return null;
}

final _dlt = RegExp(r'^(?:[A-Z]{2}-)?([A-Z0-9]{3,11})(?:-([STPG]))?$');

/// 'AD-HDFCBK-S' -> ('HDFCBK', 'S'); 'VK-IOBCHN' -> ('IOBCHN', null); 'HDFCBK' -> ('HDFCBK', null).
(String, String?) senderParts(String? sender) {
  final s = pyStrip(sender ?? '').toUpperCase().replaceAll(' ', '');
  final m = _dlt.firstMatch(s);
  if (m != null) return (m.group(1)!, m.group(2));
  return (s, null);
}

final _personal = RegExp(r'^\+?\d{10,13}$');

bool isPersonalNumber(String? sender) =>
    _personal.hasMatch((sender ?? '').replaceAll(' ', ''));

// --- dates (Python datetime.strptime semantics for the formats the engine uses) --------------

const _months = [
  'january',
  'february',
  'march',
  'april',
  'may',
  'june',
  'july',
  'august',
  'september',
  'october',
  'november',
  'december',
];
final _abbr = [for (final m in _months) m.substring(0, 3)];

/// CPython `_strptime` directive regexes (same alternation order, so backtracking matches identically).
final Map<String, String> _directive = {
  'd': r'(?<d>3[0-1]|[1-2]\d|0[1-9]|[1-9]| [1-9])',
  'm': r'(?<m>1[0-2]|0[1-9]|[1-9])',
  'y': r'(?<y>\d\d)',
  'Y': r'(?<Y>\d\d\d\d)',
  'b': '(?<b>${_abbr.join('|')})',
  'B': '(?<B>${_months.join('|')})',
  'H': r'(?<H>2[0-3]|[0-1]\d|\d)',
  'I': r'(?<I>1[0-2]|0[1-9]|[1-9]| [1-9])',
  'M': r'(?<M>[0-5]\d|\d)',
  'S': r'(?<S>6[0-1]|[0-5]\d|\d)',
  'p': r'(?<p>am|pm)',
};

final Map<String, RegExp> _fmtCache = {};

RegExp _compileFormat(String fmt) => _fmtCache.putIfAbsent(fmt, () {
  final b = StringBuffer('^');
  for (var i = 0; i < fmt.length; i++) {
    final c = fmt[i];
    if (c == '%' && i + 1 < fmt.length) {
      b.write(_directive[fmt[++i]]!);
    } else if (RegExp(r'\s').hasMatch(c)) {
      b.write(r'\s+');
    } else {
      b.write(RegExp.escape(c));
    }
  }
  b.write(r'$');
  return RegExp(b.toString(), caseSensitive: false);
});

class _Parsed {
  int? year, month, day, hour, minute, second;
  bool? pm;
}

_Parsed? _strptime(String s, String fmt) {
  final m = _compileFormat(fmt).firstMatch(s);
  if (m == null) return null;
  final p = _Parsed();
  String? g(String n) => m.groupNames.contains(n) ? m.namedGroup(n) : null;
  int? i(String n) => g(n) == null ? null : int.parse(g(n)!.trim());
  final y = g('y');
  if (y != null) {
    final v = int.parse(y);
    p.year = v <= 68 ? v + 2000 : v + 1900;
  }
  p.year = i('Y') ?? p.year;
  p.month = i('m');
  final b = g('b'), bb = g('B');
  if (b != null) p.month = _abbr.indexOf(b.toLowerCase()) + 1;
  if (bb != null) p.month = _months.indexOf(bb.toLowerCase()) + 1;
  p.day = i('d');
  p.hour = i('H');
  final hh = i('I');
  if (hh != null) {
    final pm = g('p')?.toLowerCase() == 'pm';
    p.hour = pm ? (hh == 12 ? 12 : hh + 12) : (hh == 12 ? 0 : hh);
  }
  p.minute = i('M');
  p.second = i('S');
  return p;
}

bool _validDate(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1) return false;
  final dt = DateTime.utc(y, m, d);
  return dt.year == y && dt.month == m && dt.day == d;
}

String _two(int v) => v.toString().padLeft(2, '0');

String _isoDay(int y, int m, int d) =>
    '${y.toString().padLeft(4, '0')}-${_two(m)}-${_two(d)}';

const _dateFormats = [
  '%d/%m/%y',
  '%d-%m-%y',
  '%d-%m-%Y',
  '%d/%m/%Y',
  '%Y-%m-%d',
  '%Y:%m:%d',
  '%d%b%y',
  '%d-%b-%y', //
  '%d-%b-%Y',
  '%d/%b/%Y',
  '%d/%b/%y',
  '%d-%B-%Y',
  '%d-%B-%y',
  '%d-%B,-%Y',
  '%d %b %Y',
  '%d%b%Y',
  '%d%m%y',
  '%d.%m.%Y',
  '%d.%m.%y',
];
const _timeFormats = ['%H:%M:%S', '%H:%M', '%I:%M:%S %p', '%I:%M %p'];

/// Python `iso_date(d, t)`.
String? isoDate(String? d, [String? t]) {
  if (d == null || d.isEmpty) return null;
  final ds = pyStrip(d);
  String? day;
  for (final f in _dateFormats) {
    final p = _strptime(ds, f);
    // strptime defaults: year 1900, month 1, day 1
    if (p == null) continue;
    final y = p.year ?? 1900, m = p.month ?? 1, dd = p.day ?? 1;
    if (!_validDate(y, m, dd)) continue;
    day = _isoDay(y, m, dd);
    break;
  }
  if (day == null) return null;
  if (t != null && t.isNotEmpty) {
    final ts = pyStrip(t).toUpperCase();
    for (final f in _timeFormats) {
      final p = _strptime(ts, f);
      if (p == null) continue;
      return '${day}T${_two(p.hour ?? 0)}:${_two(p.minute ?? 0)}:${_two(p.second ?? 0)}';
    }
  }
  return day;
}

const ist = Duration(hours: 5, minutes: 30);

/// Epoch ms -> naive IST date-time (all Indian bank SMS times are IST).
DateTime istFromMs(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).add(ist);

String isoSeconds(DateTime d) =>
    '${_isoDay(d.year, d.month, d.day)}T${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}';

/// Python `ms_to_iso()`.
String? msToIso(int ms) => ms == 0 ? null : isoSeconds(istFromMs(ms));

final dateRe = RegExp(
  r'\b(\d{4}-\d{2}-\d{2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[-/ ]?[A-Za-z]{3,9}[-/ ,]*\d{2,4})'
  r'(?:[ ,:]+(?:at )?(\d{1,2}:\d{2}(?::\d{2})?(?: ?[AaPp][Mm])?))?',
);
final _letter = RegExp('[A-Za-z]');

/// Python `find_date()`: first date-looking substring that parses.
String? findDate(String text) {
  for (final m in dateRe.allMatches(text)) {
    final g1 = m.group(1)!;
    final iso = isoDate(
      _letter.hasMatch(g1) ? g1.replaceAll(' ', '-') : g1,
      m.group(2),
    );
    if (iso != null) return iso;
  }
  return null;
}
