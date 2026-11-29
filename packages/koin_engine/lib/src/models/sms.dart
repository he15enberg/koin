/// A raw SMS as read from the inbox or received live.
class Sms {
  const Sms({
    required this.body,
    required this.sender,
    this.timestampMs = 0,
    this.smsId,
  });

  factory Sms.fromJson(Map<String, Object?> j) => Sms(
    body: j['body'] as String,
    sender: j['sender'] as String,
    timestampMs: (j['ts'] as num?)?.toInt() ?? 0,
    smsId: j['sms_id'] as String?,
  );

  final String body;
  final String sender;

  /// Arrival time in epoch milliseconds (0 if unknown).
  final int timestampMs;
  final String? smsId;

  Map<String, Object?> toJson() => {
    'body': body,
    'sender': sender,
    'ts': timestampMs,
    'sms_id': smsId,
  };

  @override
  bool operator ==(Object other) =>
      other is Sms &&
      other.body == body &&
      other.sender == sender &&
      other.timestampMs == timestampMs &&
      other.smsId == smsId;

  @override
  int get hashCode => Object.hash(body, sender, timestampMs, smsId);
}
