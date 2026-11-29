/// Port of `categorize.py`: user rules > learned payee map > keywords (per direction) > defaults.
///
/// Debits and credits have separate category lists. Matching is whole-word, plurals included, and the longest
/// matching keyword wins across categories ("swiggy instamart" -> Groceries beats "swiggy" -> Food & Drinks).
library;

import '../data/keywords.g.dart' as kw;
import '../models/enums.dart';
import '../models/results.dart';
import '../models/transaction.dart';
import '../parse/generic.dart' show footer;
import '../text/py.dart';

const debitDefault = 'Other', creditDefault = 'Credit';
const debitTransfer = 'Transfer', creditTransfer = 'A/C Transfer';

final _nonKey = RegExp(r"[^a-z0-9/&+.' ]+");
final _spaces = RegExp(r'\s+');

/// Lower-cased, punctuation-collapsed key used for keyword and learned-map lookups.
String normalizeMerchant(String? raw) => pyStrip(
  (raw ?? '').toLowerCase().replaceAll(_nonKey, ' ').replaceAll(_spaces, ' '),
);

/// One compiled alternation per direction; returns the category of the longest whole-word hit.
class KeywordIndex {
  KeywordIndex(
    Map<String, List<String>> table, [
    List<String> suffixWords = const [],
  ]) {
    var i = 0;
    for (final e in table.entries) {
      _order[e.key] = i++;
      for (final w in e.value) {
        _catOf.putIfAbsent(normalizeMerchant(w), () => e.key);
      }
    }
    final alts = stableSorted(
      _catOf.keys.where((k) => k.isNotEmpty),
      (a, b) => b.length.compareTo(a.length),
    );
    _rx = RegExp(
      '(?<![a-z0-9])(${alts.map(RegExp.escape).join('|')})(?:e?s)?(?![a-z0-9])',
    );
    for (final k in alts) {
      if (!k.contains(' ') && k.length >= 4 && pyIsAlnum(k)) {
        _prefix.putIfAbsent(k.substring(0, 4), () => []).add(k);
      }
    }
    _suffixes = stableSorted(
      suffixWords.where(_catOf.containsKey),
      (a, b) => b.length.compareTo(a.length),
    );
  }

  final Map<String, String> _catOf = {};
  final Map<String, int> _order = {};
  final Map<String, List<String>> _prefix = {};
  late final RegExp _rx;
  late final List<String> _suffixes;

  /// Shop word glued to a name: 'SRIRAMSTORES' -> stores. Only a short list of generic shop words.
  String? matchSuffix(String text) {
    for (final tok in pySplit(text)) {
      for (final s in _suffixes) {
        if (tok.length > s.length + 2 && tok.endsWith(s)) return _catOf[s];
      }
    }
    return null;
  }

  /// Payee names: the longest keyword wins. SMS narration ([byOrder]): the first category in list order wins.
  String? match(String text, {bool byOrder = false}) {
    String? best;
    for (final m in _rx.allMatches(text)) {
      final k = m.group(1)!;
      if (best == null) {
        best = k;
        continue;
      }
      final ko = _order[_catOf[k]]!, bo = _order[_catOf[best]]!;
      if (byOrder) {
        if (ko < bo || (ko == bo && k.length > best.length)) best = k;
      } else if (k.length > best.length ||
          (k.length == best.length && ko < bo)) {
        best = k;
      }
    }
    return best == null ? null : _catOf[best];
  }

  /// 'swiggyupi@axb' -> swiggy. Only the handle before '@', only 4+ letter single-word keywords.
  String? matchVpa(String? vpa) {
    if (vpa == null || !vpa.contains('@')) return null;
    final handle = vpa
        .split('@')[0]
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]'), '');
    for (final k in _prefix[slice(handle, 0, 4)] ?? const <String>[]) {
      if (handle.startsWith(k)) return _catOf[k];
    }
    return null;
  }
}

final debitIndex = KeywordIndex(kw.debitKeywords, kw.suffixWords);
final creditIndex = KeywordIndex(kw.creditKeywords, kw.suffixWords);

final _personName = RegExp(
  r'^(?:mr\.? |mrs\.? |ms\.? |dr\.? )?[a-z.]+(?: [a-z.]+){0,5}$',
);
final _notPersonVpa = RegExp(
  r'(?:paytmqr|q\d|bharatpe|gpay-|phonepe|merchant|\d{10})',
);

class Categorizer {
  Categorizer({this.rules = const [], Map<String, String>? learned})
    : learned = {...?learned};

  final List<UserRule> rules;
  final Map<String, String> learned;

  bool _ruleHit(UserRule r, KoinTransaction t) {
    if (r.direction != null && r.direction != t.direction) return false;
    final val =
        switch (r.field) {
          'merchant' => t.merchantRaw,
          'vpa' => t.vpa,
          'body' => t.smsBody,
          'bank' => t.bank,
          'channel' => t.channel,
          _ => null,
        } ??
        '';
    final a = t.amount.minor;
    if ((r.minAmountMinor != null && a < r.minAmountMinor!) ||
        (r.maxAmountMinor != null && a > r.maxAmountMinor!)) {
      return false;
    }
    return switch (r.op) {
      'equals' => val.toLowerCase() == r.value.toLowerCase(),
      'regex' => RegExp(r.value, caseSensitive: false).hasMatch(val),
      _ => val.toLowerCase().contains(r.value.toLowerCase()),
    };
  }

  String categorize(KoinTransaction t) {
    final side = t.direction;
    for (final r in rules) {
      if (_ruleHit(r, t)) return r.category;
    }
    final key = normalizeMerchant(
      (t.merchantRaw ?? '').isNotEmpty ? t.merchantRaw : t.vpa,
    ); // Python `merchant or vpa`
    final hit = learned[key];
    if (hit != null) return hit;
    if (t.type == TxnType.transfer) {
      return side == TxnDirection.credit ? creditTransfer : debitTransfer;
    }
    final idx = side == TxnDirection.debit ? debitIndex : creditIndex;
    final payee = [t.merchantRaw, t.vpa]
        .whereType<String>()
        .where((x) => x.isNotEmpty)
        .map(normalizeMerchant)
        .join(' ');
    final cat =
        (payee.isNotEmpty ? idx.match(payee) : null) ??
        idx.matchVpa(t.vpa) ??
        (t.merchantRaw != null && t.merchantRaw!.isNotEmpty
            ? idx.matchSuffix(normalizeMerchant(t.merchantRaw))
            : null);
    if (cat != null) return cat;
    if (t.channel == 'ATM' && side == TxnDirection.debit) return 'Other';
    // No payee keyword: read the SMS narration itself (footers stripped first).
    final body = normalizeMerchant(t.smsBody.replaceAll(footer, ''));
    final narr = (side == TxnDirection.credit || payee.isEmpty)
        ? idx.match(body, byOrder: true)
        : null;
    if (narr != null) return narr;
    if (side == TxnDirection.debit) {
      if (t.type == TxnType.investment) return 'Investment';
      if (_looksLikePerson(t)) return debitTransfer;
      return debitDefault;
    }
    return creditDefault;
  }

  static bool _looksLikePerson(KoinTransaction t) {
    final m = t.merchantRaw;
    if (m != null && m.isNotEmpty) {
      return _personName.hasMatch(normalizeMerchant(m));
    }
    final v = t.vpa;
    if (v != null && v.isNotEmpty) {
      return matchStart(_notPersonVpa, v.split('@')[0].toLowerCase()) == null;
    }
    return false;
  }
}
