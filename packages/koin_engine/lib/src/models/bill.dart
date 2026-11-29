import 'enums.dart';
import 'money.dart';

/// A bill / due reminder read from SMS. Not a transaction: nothing has moved yet.
class Bill {
  const Bill({
    required this.billId,
    required this.kind,
    required this.biller,
    required this.amountDue,
    required this.sender,
    required this.smsBody,
    this.minDue,
    this.dueDate,
    this.accountLast4,
    this.timestampMs = 0,
    this.smsId,
  });

  factory Bill.fromJson(Map<String, Object?> j) {
    final currency = (j['currency'] as String?) ?? 'INR';
    Money? m(String k) =>
        j[k] == null ? null : Money((j[k] as num).toInt(), currency);
    return Bill(
      billId: j['bill_id'] as String,
      kind: BillKind.fromWire(j['kind'] as String),
      biller: j['biller'] as String,
      amountDue: m('amount_due_minor')!,
      minDue: m('min_due_minor'),
      dueDate: j['due_date'] as String?,
      accountLast4: j['account_last4'] as String?,
      sender: j['sender'] as String,
      smsBody: j['sms_body'] as String,
      timestampMs: (j['timestamp_ms'] as num?)?.toInt() ?? 0,
      smsId: j['sms_id'] as String?,
    );
  }

  /// Same bill reminded twice -> same id.
  final String billId;
  final BillKind kind;
  final String biller;
  final Money amountDue;
  final Money? minDue;

  /// ISO date (yyyy-MM-dd).
  final String? dueDate;
  final String? accountLast4;
  final String sender;
  final String smsBody;
  final int timestampMs;
  final String? smsId;

  Map<String, Object?> toJson() => {
    'bill_id': billId,
    'kind': kind.wire,
    'biller': biller,
    'amount_due_minor': amountDue.minor,
    'min_due_minor': minDue?.minor,
    'currency': amountDue.currency,
    'due_date': dueDate,
    'account_last4': accountLast4,
    'sender': sender,
    'sms_body': smsBody,
    'timestamp_ms': timestampMs,
    'sms_id': smsId,
  };

  @override
  bool operator ==(Object other) =>
      other is Bill && other.toJson().toString() == toJson().toString();

  @override
  int get hashCode => Object.hashAll(toJson().values);
}
