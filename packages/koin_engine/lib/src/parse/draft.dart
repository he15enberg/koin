import '../models/enums.dart';
import '../text/decimal.dart';

/// Mutable working copy of a transaction while one SMS is being parsed (mirrors the Python
/// ParsedTransaction before it's frozen into a [KoinTransaction]).
class Draft {
  Draft({
    required this.amount,
    required this.type,
    required this.bankName,
    required this.sender,
    required this.smsBody,
    required this.timestampMs,
  });

  Dec amount;
  TxnType type;
  String bankName;
  String sender;
  String smsBody;
  int timestampMs;
  String? merchant;
  String? vpa;
  String? reference;
  bool refPartial = false;
  String? accountLast4;
  String? toAccount;
  Dec? balance;
  Dec? available;
  Dec? creditLimit;
  bool isFromCard = false;
  String currency = 'INR';
  String? channel;
  String? txnDate;
  String dateSource = 'body';
  String? template;

  /// Confidence in hundredths (avoids float drift; Python rounds to 2 places).
  int confidence100 = 100;
  String? smsId;
}
