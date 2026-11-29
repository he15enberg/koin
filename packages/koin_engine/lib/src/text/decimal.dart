/// Exact decimal values as the Python engine's `Decimal` sees them: the minor-unit integer plus the
/// canonical string `str(Decimal(s))` (used in a few places where Python formats the amount).
library;

import 'py.dart';

class Dec {
  const Dec(this.unscaled, this.scale);

  /// Digits without the decimal point, e.g. 12500050 for "125000.50" (scale 2).
  final BigInt unscaled;

  /// Number of fraction digits as written.
  final int scale;

  bool get isPositive => unscaled > BigInt.zero;

  /// Value in paise (2 decimal places). Extra fraction digits are truncated (bank SMS never print
  /// a non-zero 3rd decimal; the Python export would refuse such a value).
  int get minor {
    if (scale <= 2) return (unscaled * BigInt.from(10).pow(2 - scale)).toInt();
    return (unscaled ~/ BigInt.from(10).pow(scale - 2)).toInt();
  }

  /// `Decimal * int` (Python keeps the scale).
  Dec times(int factor) => Dec(unscaled * BigInt.from(factor), scale);

  /// Python `str(Decimal)` for these plain values: no leading zeros, fraction digits kept as written.
  @override
  String toString() {
    final neg = unscaled.isNegative;
    var digits = unscaled.abs().toString();
    if (scale == 0) return '${neg ? '-' : ''}$digits';
    digits = digits.padLeft(scale + 1, '0');
    final i = digits.substring(0, digits.length - scale);
    final f = digits.substring(digits.length - scale);
    return '${neg ? '-' : ''}$i.$f';
  }

  bool equalsValue(Dec o) => _cmp(o) == 0;

  int _cmp(Dec o) {
    final s = scale > o.scale ? scale : o.scale;
    final a = unscaled * BigInt.from(10).pow(s - scale);
    final b = o.unscaled * BigInt.from(10).pow(s - o.scale);
    return a.compareTo(b);
  }
}

final _plain = RegExp(r'^(-?)(\d+)(?:\.(\d*))?$');

/// Python `to_decimal()`: '1,25,000.50' -> 125000.50; tolerates trailing dots and a leading '.'.
Dec? toDecimal(String? raw) {
  if (raw == null) return null;
  var s = rstripChars(pyStrip(raw.replaceAll(',', '')), '.');
  if (s.startsWith('.')) s = '0$s';
  if (s.isEmpty) return null;
  final m = _plain.firstMatch(s);
  if (m == null) return null;
  final frac = m.group(3) ?? '';
  final unscaled = BigInt.parse('${m.group(1)}${m.group(2)}$frac');
  return Dec(unscaled, frac.length);
}
