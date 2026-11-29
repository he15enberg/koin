import 'balance_snapshot.dart';
import 'bill.dart';
import 'enums.dart';
import 'transaction.dart';

/// Why an SMS is not a transaction.
class Rejection {
  const Rejection(this.reason, {this.bank});

  final RejectionReason reason;
  final String? bank;

  Map<String, Object?> toJson() => {'reason': reason.wire, 'bank_name': bank};
}

/// Result of parsing one SMS: exactly one of [transaction] or [rejection] is set.
/// A rejected bill-due SMS also carries a [bill]; a rejected balance-only SMS carries a [balance].
class ParseResult {
  const ParseResult.transaction(KoinTransaction this.transaction)
    : rejection = null,
      bill = null,
      balance = null;

  const ParseResult.rejected(
    Rejection this.rejection, {
    this.bill,
    this.balance,
  }) : transaction = null;

  final KoinTransaction? transaction;
  final Rejection? rejection;
  final Bill? bill;
  final BalanceSnapshot? balance;

  bool get isTransaction => transaction != null;

  Map<String, Object?> toJson() => {
    'kind': isTransaction ? 'transaction' : 'rejected',
    'transaction': transaction?.toJson(),
    'rejection': rejection?.toJson(),
    'bill': bill?.toJson(),
    'balance': balance?.toJson(),
  };
}

/// A transaction dropped as a duplicate of another.
class Duplicate {
  const Duplicate(this.transaction, this.reason);

  /// The dropped transaction; its `duplicateOf` holds the kept transaction's id.
  final KoinTransaction transaction;
  final DuplicateReason reason;
}

/// Result of reconciling a batch of transactions.
class ReconcileResult {
  const ReconcileResult({
    required this.kept,
    this.duplicates = const [],
    this.selfTransfers = const [],
  });

  /// Unique transactions, with merges, bank fixes and TRANSFER typing applied.
  final List<KoinTransaction> kept;
  final List<Duplicate> duplicates;

  /// (outgoing, incoming) pairs between the user's own accounts.
  final List<(KoinTransaction, KoinTransaction)> selfTransfers;
}

/// A user rule for categorisation (app-defined, applied before keywords).
class UserRule {
  const UserRule({
    required this.field,
    required this.op,
    required this.value,
    required this.category,
    this.direction,
    this.minAmountMinor,
    this.maxAmountMinor,
  });

  /// `merchant` | `vpa` | `body` | `bank` | `channel`.
  final String field;

  /// `contains` | `equals` | `regex`.
  final String op;
  final String value;
  final String category;
  final TxnDirection? direction;
  final int? minAmountMinor;
  final int? maxAmountMinor;
}
