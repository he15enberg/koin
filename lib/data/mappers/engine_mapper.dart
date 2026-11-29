import 'package:drift/drift.dart';
import 'package:koin_engine/koin_engine.dart';

import '../db/app_database.dart';
import '../models/read_models.dart';

/// The ONLY place that knows both koin_engine models and drift rows.
abstract final class EngineMapper {
  static const _istOffsetMs = (5 * 60 + 30) * 60 * 1000;
  static final _isoDay = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final _isoDateTime = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})(?::(\d{2}))?$',
  );
  static final _spaces = RegExp(r'\s+');

  /// Epoch ms used to sort and filter transactions.
  ///
  /// The engine's `txnDate` is IST, either a date-time or just a date. For a date-only value we use the SMS
  /// arrival time when it falls on that same IST day (keeps same-day order), else midnight IST.
  static int txnAtMs(String? txnDate, int smsTimestampMs) {
    if (txnDate != null) {
      final dt = _isoDateTime.firstMatch(txnDate);
      if (dt != null) {
        final g = [for (var i = 1; i <= 6; i++) int.parse(dt.group(i) ?? '0')];
        return DateTime.utc(
              g[0],
              g[1],
              g[2],
              g[3],
              g[4],
              g[5],
            ).millisecondsSinceEpoch -
            _istOffsetMs;
      }
      final d = _isoDay.firstMatch(txnDate);
      if (d != null) {
        final dayStart =
            DateTime.utc(
              int.parse(d.group(1)!),
              int.parse(d.group(2)!),
              int.parse(d.group(3)!),
            ).millisecondsSinceEpoch -
            _istOffsetMs;
        final sameDay =
            smsTimestampMs >= dayStart &&
            smsTimestampMs < dayStart + Duration.millisecondsPerDay;
        return sameDay ? smsTimestampMs : dayStart;
      }
    }
    return smsTimestampMs;
  }

  /// Normalised payee identity used for merchant rules: lower-case, single-spaced display name, else the VPA.
  static String? payeeKey(String? payee, String? vpa) {
    final raw = (payee != null && payee.trim().isNotEmpty) ? payee : vpa;
    if (raw == null) return null;
    final k = raw.trim().toLowerCase().replaceAll(_spaces, ' ');
    return k.isEmpty ? null : k;
  }

  // ---------------------------------------------------------------- engine -> rows

  /// Engine-owned columns only, so an upsert never clobbers the user's edits.
  static TransactionsCompanion toCompanion(
    KoinTransaction t, {
    required int nowMs,
  }) => TransactionsCompanion(
    txnId: Value(t.txnId),
    smsKey: Value(t.smsId ?? t.txnId),
    direction: Value(t.direction.wire),
    type: Value(t.type.wire),
    amountMinor: Value(t.amount.minor),
    currency: Value(t.currency),
    bank: Value(t.bank),
    reportedBank: Value(t.reportedBank),
    accountLast4: Value(t.accountLast4),
    toAccount: Value(t.toAccount),
    payee: Value(t.payee),
    payeeKey: Value(payeeKey(t.payee, t.vpa)),
    payeeType: Value(t.payeeType.wire),
    merchantRaw: Value(t.merchantRaw),
    vpa: Value(t.vpa),
    reference: Value(t.reference),
    refPartial: Value(t.refPartial),
    balanceMinor: Value(t.balance?.minor),
    availableMinor: Value(t.available?.minor),
    creditLimitMinor: Value(t.creditLimit?.minor),
    channel: Value(t.channel),
    isFromCard: Value(t.isFromCard),
    txnDate: Value(t.txnDate),
    txnAt: Value(txnAtMs(t.txnDate, t.smsTimestampMs)),
    dateSource: Value(t.dateSource),
    category: Value(t.category),
    confidence: Value(t.confidence),
    template: Value(t.template),
    sender: Value(t.sender),
    smsBody: Value(t.smsBody),
    smsTimestampMs: Value(t.smsTimestampMs),
    createdAt: Value(nowMs),
    updatedAt: Value(nowMs),
  );

  static BillsCompanion billToCompanion(
    Bill b, {
    required int nowMs,
    String? smsKey,
  }) => BillsCompanion(
    billId: Value(b.billId),
    kind: Value(b.kind.wire),
    biller: Value(b.biller),
    amountDueMinor: Value(b.amountDue.minor),
    minDueMinor: Value(b.minDue?.minor),
    dueDate: Value(b.dueDate),
    accountLast4: Value(b.accountLast4),
    smsKey: Value(smsKey ?? b.smsId ?? b.billId),
    createdAt: Value(nowMs),
  );

  static BalanceSnapshotsCompanion snapshotToCompanion(
    BalanceSnapshot s, {
    String? smsKey,
  }) => BalanceSnapshotsCompanion(
    bank: Value(s.bank),
    accountLast4: Value(s.accountLast4),
    asOf: Value(s.asOf),
    balanceMinor: Value(s.balance?.minor),
    availableMinor: Value(s.available?.minor),
    creditLimitMinor: Value(s.creditLimit?.minor),
    source: Value(s.source),
    txnId: Value(s.txnId),
    smsKey: Value(smsKey ?? s.smsId ?? s.txnId),
  );

  static SmsLogCompanion smsLog(
    Sms sms, {
    required String smsKey,
    required String status,
    String? reason,
    String? txnId,
    String origin = 'inbox',
    required int nowMs,
  }) => SmsLogCompanion(
    smsKey: Value(smsKey),
    sender: Value(sms.sender),
    body: Value(sms.body),
    timestampMs: Value(sms.timestampMs),
    status: Value(status),
    reason: Value(reason),
    txnId: Value(txnId),
    processedAt: Value(nowMs),
    origin: Value(origin),
  );

  // ---------------------------------------------------------------- rows -> engine

  /// Back to an engine model, so stored rows can be reconciled against a new import batch.
  /// User-owned columns are not part of the engine model.
  static KoinTransaction fromRow(TxnRow r) {
    Money? m(int? v) => v == null ? null : Money(v, r.currency);
    return KoinTransaction(
      txnId: r.txnId,
      direction: TxnDirection.fromWire(r.direction),
      type: TxnType.fromWire(r.type),
      amount: Money(r.amountMinor, r.currency),
      bank: r.bank,
      sender: r.sender,
      smsBody: r.smsBody,
      smsTimestampMs: r.smsTimestampMs,
      txnDate: r.txnDate,
      reportedBank: r.reportedBank,
      accountLast4: r.accountLast4,
      toAccount: r.toAccount,
      payee: r.payee,
      payeeType: PayeeType.fromWire(r.payeeType),
      merchantRaw: r.merchantRaw,
      vpa: r.vpa,
      reference: r.reference,
      refPartial: r.refPartial,
      balance: m(r.balanceMinor),
      available: m(r.availableMinor),
      creditLimit: m(r.creditLimitMinor),
      channel: r.channel,
      isFromCard: r.isFromCard,
      dateSource: r.dateSource,
      category: r.category,
      confidence: r.confidence,
      template: r.template,
      smsId: r.smsKey,
    );
  }

  /// Status string for a parse result without a transaction.
  static String statusOf(ParseResult r) => r.isTransaction
      ? SmsStatus.txn
      : r.bill != null
      ? SmsStatus.bill
      : r.balance != null
      ? SmsStatus.balance
      : SmsStatus.rejected;
}
