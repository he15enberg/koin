import 'money.dart';

/// An account balance as reported by an SMS at a point in time.
class BalanceSnapshot {
  const BalanceSnapshot({
    required this.bank,
    this.accountLast4,
    this.asOf,
    this.balance,
    this.available,
    this.creditLimit,
    this.source = 'transaction',
    this.smsId,
    this.txnId,
  });

  factory BalanceSnapshot.fromJson(Map<String, Object?> j) {
    final currency = (j['currency'] as String?) ?? 'INR';
    Money? m(String k) =>
        j[k] == null ? null : Money((j[k] as num).toInt(), currency);
    return BalanceSnapshot(
      bank: j['bank_name'] as String,
      accountLast4: j['account_last4'] as String?,
      asOf: j['as_of'] as String?,
      balance: m('balance_minor'),
      available: m('available_minor'),
      creditLimit: m('credit_limit_minor'),
      source: (j['source'] as String?) ?? 'transaction',
      smsId: j['sms_id'] as String?,
      txnId: j['txn_id'] as String?,
    );
  }

  final String bank;
  final String? accountLast4;

  /// ISO date-time (SMS arrival time, else the date printed in the SMS).
  final String? asOf;
  final Money? balance;
  final Money? available;

  /// Available card limit.
  final Money? creditLimit;

  /// `transaction` (from a transaction SMS) or `balance_sms` (balance-only alert).
  final String source;
  final String? smsId;
  final String? txnId;

  Map<String, Object?> toJson() => {
    'bank_name': bank,
    'account_last4': accountLast4,
    'as_of': asOf,
    'balance_minor': balance?.minor,
    'available_minor': available?.minor,
    'credit_limit_minor': creditLimit?.minor,
    'currency': (balance ?? available ?? creditLimit)?.currency ?? 'INR',
    'source': source,
    'sms_id': smsId,
    'txn_id': txnId,
  };

  @override
  bool operator ==(Object other) =>
      other is BalanceSnapshot &&
      other.toJson().toString() == toJson().toString();

  @override
  int get hashCode => Object.hashAll(toJson().values);
}
