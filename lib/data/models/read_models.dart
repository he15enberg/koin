import '../db/app_database.dart';
import 'ist_month.dart';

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

  /// When it happened, in the phone's local time.
  DateTime get at => DateTime.fromMillisecondsSinceEpoch(row.txnAt);

  /// Payee to show: clean name, else the UPI handle, else 'Unknown'.
  String get displayName {
    final p = row.payee?.trim();
    if (p != null && p.isNotEmpty) return p;
    final v = row.vpa?.trim();
    return (v != null && v.isNotEmpty) ? v : 'Unknown';
  }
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

/// Spend and income in one IST month, in paise.
class MonthTotal {
  const MonthTotal({
    required this.month,
    required this.debitMinor,
    required this.creditMinor,
  });

  final IstMonth month;
  final int debitMinor;
  final int creditMinor;
}

/// Spend at one payee over a period, in paise.
class PayeeTotal {
  const PayeeTotal({
    required this.name,
    required this.totalMinor,
    required this.count,
  });

  final String name;
  final int totalMinor;
  final int count;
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
