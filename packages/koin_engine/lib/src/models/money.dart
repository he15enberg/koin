/// An exact amount in minor units (paise for INR). Never use double for money.
class Money implements Comparable<Money> {
  const Money(this.minor, [this.currency = 'INR']);

  /// Parses SMS-style amounts: "1,25,000.50", "250", ".50", "1,000.". Returns null if not a number.
  /// At most 2 decimals are kept (bank SMS never print more).
  static Money? tryParse(String? raw, [String currency = 'INR']) {
    if (raw == null) return null;
    var s = raw.replaceAll(',', '').trim();
    while (s.endsWith('.')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.startsWith('.')) s = '0$s';
    final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(s);
    if (m == null) return null;
    final rupees = int.parse(m.group(1)!);
    final frac = (m.group(2) ?? '').padRight(2, '0');
    return Money(rupees * 100 + int.parse(frac), currency);
  }

  final int minor;
  final String currency;

  bool get isZero => minor == 0;

  Money operator +(Money o) => Money(minor + _same(o).minor, currency);
  Money operator -(Money o) => Money(minor - _same(o).minor, currency);

  Money _same(Money o) {
    if (o.currency != currency) {
      throw ArgumentError('currency mismatch: $currency vs ${o.currency}');
    }
    return o;
  }

  /// Plain decimal string with 2 places: 12500050 -> "125000.50".
  String toDecimalString() {
    final sign = minor < 0 ? '-' : '';
    final a = minor.abs();
    return '$sign${a ~/ 100}.${(a % 100).toString().padLeft(2, '0')}';
  }

  @override
  int compareTo(Money other) => minor.compareTo(_same(other).minor);

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '$currency ${toDecimalString()}';
}
