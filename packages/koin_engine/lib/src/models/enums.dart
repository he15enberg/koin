/// Enums shared by the engine models. `wire` is the value used in JSON and golden files
/// (matches the Python engine's `to_dict()` output).
library;

/// Money out of (debit) or into (credit) the user's account.
enum TxnDirection {
  debit('debit'),
  credit('credit');

  const TxnDirection(this.wire);
  final String wire;

  static TxnDirection fromWire(String v) =>
      values.firstWhere((e) => e.wire == v);
}

/// What kind of transaction it is.
enum TxnType {
  expense('EXPENSE'), // money out of a bank account
  income('INCOME'), // money in
  creditCard('CREDIT'), // spend on a credit card
  transfer('TRANSFER'), // between the user's own accounts
  investment('INVESTMENT'); // SIP, broker, mutual fund

  const TxnType(this.wire);
  final String wire;

  static TxnType fromWire(String v) => values.firstWhere((e) => e.wire == v);
}

enum PayeeType {
  merchant('merchant'),
  person('person'),
  unknown('unknown');

  const PayeeType(this.wire);
  final String wire;

  static PayeeType fromWire(String? v) =>
      values.firstWhere((e) => e.wire == v, orElse: () => PayeeType.unknown);
}

/// Why an SMS is not a transaction.
enum RejectionReason {
  emptyOrOversized('empty_or_oversized'),
  advisory('advisory'),
  nonBankSender('non_bank_sender'),
  personalSender('personal_sender'),
  promotionalSender('promotional_sender'),
  governmentSender('government_sender'),
  otp('otp'),
  transferConfirmation('transfer_confirmation'),
  bounced('bounced'),
  collectRequest('collect_request'),
  failed('failed'),
  balanceInfo('balance_info'),
  pending('pending'),
  futureDebit('future_debit'),
  reminderDue('reminder_due'),
  emiOrConversion('emi_or_conversion'),
  blockedNotDebited('blocked_not_debited'),
  rewardPoints('reward_points'),
  promo('promo'),
  serviceAlert('service_alert'),
  noAmount('no_amount'),
  unrecognized('unrecognized');

  const RejectionReason(this.wire);
  final String wire;

  static RejectionReason fromWire(String v) => values.firstWhere(
    (e) => e.wire == v,
    orElse: () => RejectionReason.unrecognized,
  );
}

enum BillKind {
  creditCard('credit_card'),
  loan('loan'),
  utility('utility'),
  telecom('telecom'),
  insurance('insurance'),
  other('other');

  const BillKind(this.wire);
  final String wire;

  static BillKind fromWire(String v) =>
      values.firstWhere((e) => e.wire == v, orElse: () => BillKind.other);
}

/// Why a transaction was dropped as a duplicate in reconcile().
enum DuplicateReason {
  identicalSms('identical_sms'),
  iobPair('iob_pair'),
  sameReference('same_reference'),
  sameContentInWindow('same_content_in_window'),
  cardPaymentPair('card_payment_pair');

  const DuplicateReason(this.wire);
  final String wire;

  static DuplicateReason fromWire(String v) =>
      values.firstWhere((e) => e.wire == v);
}
