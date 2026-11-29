import 'enums.dart';
import 'money.dart';

/// One transaction read from a bank SMS.
///
/// JSON keys mirror the Python engine's `ParsedTransaction.to_dict()` (snake_case), so golden files compare 1:1.
/// Money is serialised as `<field>_minor` (integer paise) plus `currency`.
class KoinTransaction {
  const KoinTransaction({
    required this.txnId,
    required this.direction,
    required this.type,
    required this.amount,
    required this.bank,
    required this.sender,
    required this.smsBody,
    required this.smsTimestampMs,
    required this.txnDate,
    this.reportedBank,
    this.accountLast4,
    this.toAccount,
    this.payee,
    this.payeeType = PayeeType.unknown,
    this.merchantRaw,
    this.vpa,
    this.reference,
    this.refPartial = false,
    this.balance,
    this.available,
    this.creditLimit,
    this.channel,
    this.isFromCard = false,
    this.dateSource = 'body',
    this.category,
    this.confidence = 1.0,
    this.template,
    this.smsId,
    this.duplicateOf,
  });

  factory KoinTransaction.fromJson(Map<String, Object?> j) {
    final currency = (j['currency'] as String?) ?? 'INR';
    Money? m(String key) {
      final v = j['${key}_minor'];
      return v == null ? null : Money((v as num).toInt(), currency);
    }

    return KoinTransaction(
      txnId: j['txn_id'] as String,
      direction: TxnDirection.fromWire(j['direction'] as String),
      type: TxnType.fromWire(j['type'] as String),
      amount: m('amount')!,
      bank: j['bank_name'] as String,
      sender: j['sender'] as String,
      smsBody: j['sms_body'] as String,
      smsTimestampMs: (j['timestamp_ms'] as num?)?.toInt() ?? 0,
      txnDate: j['txn_date'] as String?,
      reportedBank: j['reported_bank'] as String?,
      accountLast4: j['account_last4'] as String?,
      toAccount: j['to_account'] as String?,
      payee: j['payee'] as String?,
      payeeType: PayeeType.fromWire(j['payee_type'] as String?),
      merchantRaw: j['merchant'] as String?,
      vpa: j['vpa'] as String?,
      reference: j['reference'] as String?,
      refPartial: (j['ref_partial'] as bool?) ?? false,
      balance: m('balance'),
      available: m('available'),
      creditLimit: m('credit_limit'),
      channel: j['channel'] as String?,
      isFromCard: (j['is_from_card'] as bool?) ?? false,
      dateSource: (j['date_source'] as String?) ?? 'body',
      category: j['category'] as String?,
      confidence: (j['confidence'] as num?)?.toDouble() ?? 1.0,
      template: j['template'] as String?,
      smsId: j['sms_id'] as String?,
      duplicateOf: j['duplicate_of'] as String?,
    );
  }

  /// Stable id of the source SMS (sender core | normalised body | time). Re-scanning gives the same id.
  final String txnId;
  final TxnDirection direction;
  final TxnType type;
  final Money amount;

  /// The account's real bank (see [reportedBank]).
  final String bank;

  /// Set when another bank's UPI app reported this account (SBI UPI SMS about an HDFC account).
  final String? reportedBank;
  final String? accountLast4;
  final String? toAccount;

  /// Clean display name ("Swiggy", "Ramesh Kumar", "UPI •3210").
  final String? payee;
  final PayeeType payeeType;

  /// Merchant text exactly as read from the SMS.
  final String? merchantRaw;
  final String? vpa;
  final String? reference;

  /// True when the bank printed only a prefix of the reference (IOB "SB-" SMS).
  final bool refPartial;
  final Money? balance;
  final Money? available;

  /// Available credit-card limit; never mixed with [balance].
  final Money? creditLimit;

  /// UPI, CARD, ATM, NEFT, IMPS, NETBANKING, CASH, UPI_LITE.
  final String? channel;
  final bool isFromCard;

  /// ISO date or date-time of the transaction.
  final String? txnDate;

  /// `body`, `sms_timestamp`, or `sms_timestamp_body_date_implausible`.
  final String dateSource;

  /// Engine's default category (the app may override it).
  final String? category;

  /// 1.0 for an exact bank template, < 1.0 for the generic extractor.
  final double confidence;

  /// Which template produced it (`GENERIC` for the fallback).
  final String? template;
  final String sender;
  final String smsBody;
  final int smsTimestampMs;
  final String? smsId;

  /// On a dropped duplicate: the [txnId] it was merged into.
  final String? duplicateOf;

  String get currency => amount.currency;

  static const _unset = Object();

  KoinTransaction copyWith({
    TxnType? type,
    String? bank,
    Object? reportedBank = _unset,
    Object? accountLast4 = _unset,
    Object? payee = _unset,
    PayeeType? payeeType,
    Object? merchantRaw = _unset,
    Object? vpa = _unset,
    Object? balance = _unset,
    Object? available = _unset,
    Object? channel = _unset,
    Object? txnDate = _unset,
    String? dateSource,
    Object? category = _unset,
    double? confidence,
    Object? duplicateOf = _unset,
  }) {
    T pick<T>(Object? v, T current) => identical(v, _unset) ? current : v as T;
    return KoinTransaction(
      txnId: txnId,
      direction: direction,
      type: type ?? this.type,
      amount: amount,
      bank: bank ?? this.bank,
      sender: sender,
      smsBody: smsBody,
      smsTimestampMs: smsTimestampMs,
      txnDate: pick(txnDate, this.txnDate),
      reportedBank: pick(reportedBank, this.reportedBank),
      accountLast4: pick(accountLast4, this.accountLast4),
      toAccount: toAccount,
      payee: pick(payee, this.payee),
      payeeType: payeeType ?? this.payeeType,
      merchantRaw: pick(merchantRaw, this.merchantRaw),
      vpa: pick(vpa, this.vpa),
      reference: reference,
      refPartial: refPartial,
      balance: pick(balance, this.balance),
      available: pick(available, this.available),
      creditLimit: creditLimit,
      channel: pick(channel, this.channel),
      isFromCard: isFromCard,
      dateSource: dateSource ?? this.dateSource,
      category: pick(category, this.category),
      confidence: confidence ?? this.confidence,
      template: template,
      smsId: smsId,
      duplicateOf: pick(duplicateOf, this.duplicateOf),
    );
  }

  Map<String, Object?> toJson() => {
    'txn_id': txnId,
    'direction': direction.wire,
    'type': type.wire,
    'amount_minor': amount.minor,
    'currency': amount.currency,
    'bank_name': bank,
    'reported_bank': reportedBank,
    'account_last4': accountLast4,
    'to_account': toAccount,
    'payee': payee,
    'payee_type': payeeType.wire,
    'merchant': merchantRaw,
    'vpa': vpa,
    'reference': reference,
    'ref_partial': refPartial,
    'balance_minor': balance?.minor,
    'available_minor': available?.minor,
    'credit_limit_minor': creditLimit?.minor,
    'channel': channel,
    'is_from_card': isFromCard,
    'txn_date': txnDate,
    'date_source': dateSource,
    'category': category,
    'confidence': confidence,
    'template': template,
    'sender': sender,
    'sms_body': smsBody,
    'timestamp_ms': smsTimestampMs,
    'sms_id': smsId,
    'duplicate_of': duplicateOf,
  };

  @override
  bool operator ==(Object other) =>
      other is KoinTransaction && _eq(other.toJson(), toJson());

  @override
  int get hashCode => Object.hashAll(toJson().values);

  @override
  String toString() =>
      'KoinTransaction(${direction.wire} $amount ${payee ?? merchantRaw ?? '?'} @ $bank)';
}

bool _eq(Map<String, Object?> a, Map<String, Object?> b) {
  if (a.length != b.length) return false;
  for (final k in a.keys) {
    if (a[k] != b[k]) return false;
  }
  return true;
}
