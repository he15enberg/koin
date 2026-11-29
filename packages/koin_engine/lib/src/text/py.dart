/// Small helpers that reproduce Python string / `re` semantics the reference engine relies on.
/// Keeping them in one place makes the port line-for-line comparable with the Python source.
library;

/// Compiles a Python-syntax pattern: `(?P<name>…)` -> `(?<name>…)`. [i] = re.I, [s] = re.S.
RegExp pyRe(String pattern, {bool i = false, bool s = false}) =>
    RegExp(pattern.replaceAll('(?P<', '(?<'), caseSensitive: !i, dotAll: s);

final Map<RegExp, RegExp> _anchored = {};

/// Python `re.fullmatch`.
RegExpMatch? fullMatch(RegExp re, String text) {
  final a = _anchored.putIfAbsent(
    re,
    () => RegExp(
      '^(?:${re.pattern})\$',
      caseSensitive: re.isCaseSensitive,
      dotAll: re.isDotAll,
    ),
  );
  return a.firstMatch(text);
}

/// Python `re.match` (anchored at the start only).
Match? matchStart(RegExp re, String text) => re.matchAsPrefix(text);

/// Python's `str.isspace()` characters (differs from JS `\s`: includes \x1c-\x1f and \x85, excludes U+FEFF).
/// Built from code points so no invisible characters live in the source.
final String pyWs =
    '[\t\n\x0B\f\r\x1C-\x1F \x85\xA0'
    '${String.fromCharCode(0x1680)}${String.fromCharCode(0x2000)}-${String.fromCharCode(0x200A)}'
    '${String.fromCharCodes(const [0x2028, 0x2029, 0x202F, 0x205F, 0x3000])}]';
final _wsRun = RegExp('$pyWs+');
final _wsEdge = RegExp('^$pyWs+|$pyWs+\$');

/// `re.sub(r"\s+", " ", s).strip()` with Python whitespace semantics.
String collapseWs(String s) =>
    s.replaceAll(_wsRun, ' ').replaceAll(_wsEdge, '');

/// Python `str.strip()` (whitespace).
String pyStrip(String s) => s.replaceAll(_wsEdge, '');

/// Python `str.strip(chars)`.
String stripChars(String s, String chars) {
  var a = 0, b = s.length;
  while (a < b && chars.contains(s[a])) {
    a++;
  }
  while (b > a && chars.contains(s[b - 1])) {
    b--;
  }
  return s.substring(a, b);
}

/// Python `str.rstrip(chars)`.
String rstripChars(String s, String chars) {
  var b = s.length;
  while (b > 0 && chars.contains(s[b - 1])) {
    b--;
  }
  return s.substring(0, b);
}

/// Python `str.split()` with no argument.
List<String> pySplit(String s) =>
    s.split(_wsRun).where((p) => p.isNotEmpty).toList();

bool _cased(String ch) => ch.toUpperCase() != ch.toLowerCase();

/// Python `str.isupper()`: at least one cased char and all cased chars upper.
bool pyIsUpper(String s) {
  var cased = false;
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if (_cased(ch)) {
      cased = true;
      if (ch != ch.toUpperCase()) return false;
    }
  }
  return cased;
}

/// Python `str.islower()`.
bool pyIsLower(String s) {
  var cased = false;
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if (_cased(ch)) {
      cased = true;
      if (ch != ch.toLowerCase()) return false;
    }
  }
  return cased;
}

final _alnum = RegExp(r'^[\p{L}\p{N}]+$', unicode: true);

/// Python `str.isalnum()`.
bool pyIsAlnum(String s) => s.isNotEmpty && _alnum.hasMatch(s);

/// Python `str.isascii()`.
bool pyIsAscii(String s) => s.codeUnits.every((c) => c < 128);

/// Python slice `s[a:b]` clamped to bounds (no negative indices needed here).
String slice(String s, int a, [int? b]) {
  final start = a.clamp(0, s.length);
  final end = (b ?? s.length).clamp(start, s.length);
  return s.substring(start, end);
}

/// Python `str[-n:]`.
String lastN(String s, int n) => s.length <= n ? s : s.substring(s.length - n);

/// Stable sort (Dart's List.sort is not stable; Python's sorted() is).
List<T> stableSorted<T>(Iterable<T> items, int Function(T a, T b) compare) {
  final indexed = items.toList().asMap().entries.toList();
  indexed.sort((x, y) {
    final c = compare(x.value, y.value);
    return c != 0 ? c : x.key.compareTo(y.key);
  });
  return [for (final e in indexed) e.value];
}

/// Escapes a literal for use inside a RegExp (Python `re.escape` equivalent for our inputs).
String reEscape(String s) => RegExp.escape(s);
