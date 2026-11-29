/// A calendar month in India Standard Time, as an epoch-ms range `[startMs, endMs)`.
///
/// Transactions are stored with IST-based `txnAt`, so month screens must use IST boundaries no matter what
/// timezone the phone is set to.
class IstMonth {
  const IstMonth(this.year, this.month) : assert(month >= 1 && month <= 12);

  /// The IST month containing [instant].
  factory IstMonth.of(DateTime instant) {
    final ist = instant.toUtc().add(offset);
    return IstMonth(ist.year, ist.month);
  }

  static const offset = Duration(hours: 5, minutes: 30);

  final int year;
  final int month;

  int get startMs =>
      DateTime.utc(year, month).subtract(offset).millisecondsSinceEpoch;
  int get endMs => next.startMs;

  IstMonth get next =>
      month == 12 ? IstMonth(year + 1, 1) : IstMonth(year, month + 1);
  IstMonth get previous =>
      month == 1 ? IstMonth(year - 1, 12) : IstMonth(year, month - 1);

  @override
  bool operator ==(Object other) =>
      other is IstMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
