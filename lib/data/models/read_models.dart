import '../db/app_database.dart';

/// A stored transaction plus the category the UI should show.
///
/// Shown category = the user's own pick ?? a remembered merchant rule ?? the engine's category ?? 'Other'.
class TransactionView {
  const TransactionView({
    required this.row,
    required this.category,
    required this.source,
  });

  final TxnRow row;
  final String category;
  final CategorySource source;

  String get id => row.txnId;
  bool get isDebit => row.direction == 'debit';
  int get amountMinor => row.amountMinor;
  DateTime get at =>
      DateTime.fromMillisecondsSinceEpoch(row.txnAt, isUtc: true);
}

/// Where a shown category came from.
enum CategorySource { user, rule, engine, fallback }

/// Money in and out over a period, in paise. Excludes transfers between own accounts and excluded rows.
class PeriodTotals {
  const PeriodTotals({required this.debitMinor, required this.creditMinor});

  static const zero = PeriodTotals(debitMinor: 0, creditMinor: 0);

  final int debitMinor;
  final int creditMinor;

  int get netMinor => creditMinor - debitMinor;

  @override
  bool operator ==(Object other) =>
      other is PeriodTotals &&
      other.debitMinor == debitMinor &&
      other.creditMinor == creditMinor;

  @override
  int get hashCode => Object.hash(debitMinor, creditMinor);

  @override
  String toString() => 'PeriodTotals(debit: $debitMinor, credit: $creditMinor)';
}

/// Total per shown category over a period, in paise.
class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.isDebit,
    required this.totalMinor,
    required this.count,
  });

  final String category;
  final bool isDebit;
  final int totalMinor;
  final int count;

  @override
  String toString() =>
      'CategoryTotal($category, ${isDebit ? 'debit' : 'credit'}, $totalMinor, x$count)';
}

/// What happened to one SMS during ingestion. Stored in `sms_log.status`.
abstract final class SmsStatus {
  /// The inbox copy of an SMS already processed live (reason = `echo:<live sms key>`).
  static const echo = 'echo';
  static const txn = 'txn';
  static const duplicate = 'duplicate';
  static const rejected = 'rejected';
  static const bill = 'bill';
  static const balance = 'balance';
  static const error = 'error';
}

/// Bill states. Stored in `bills.status`.
abstract final class BillStatus {
  static const due = 'due';
  static const paid = 'paid';
  static const dismissed = 'dismissed';
}
