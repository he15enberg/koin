import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../banks/banks.dart';
import '../batch/dedupe.dart' as batch;
import '../categorize/categorizer.dart';
import '../models/balance_snapshot.dart';
import '../models/bill.dart';
import '../models/enums.dart';
import '../models/money.dart';
import '../models/results.dart';
import '../models/sms.dart';
import '../models/transaction.dart';
import '../parse/bills.dart';
import '../parse/draft.dart';
import '../parse/filters.dart';
import '../parse/generic.dart' as generic;
import '../parse/payee.dart';
import '../text/decimal.dart';
import '../text/py.dart';
import '../text/text.dart';

final _unglue = RegExp(
  r'(?<=\d)(?=(?:debited|credited|received|withdrawn|spent|sent|will|is|was|has|from|to|on|at|by|via)\b)',
  caseSensitive: false,
);
final _looseBal = RegExp(
  '\\bbal(?:ance)?\\b.{0,40}?\\b(?:is|:)\\s*(?:Rs\\.?|INR|₹)\\s*\\.?\\s*${generic.num}',
  caseSensitive: false,
);
final _moneyish = RegExp(
  r'(?:Rs\.?|INR|₹)\s*\.?\s*\d|\d\s*(?:Rs|INR)\b',
  caseSensitive: false,
);
final _debitedCredited = RegExp(
  r'\b(?:debited|credited)\b',
  caseSensitive: false,
);
final _spaces = RegExp(r'\s+');

/// The Koin SMS engine. Stateless and pure: no I/O, no database, no Flutter.
///
/// ```dart
/// final engine = KoinEngine();
/// final r = engine.parse(Sms(body: body, sender: 'VM-HDFCBK-S', timestampMs: ts));
/// if (r.isTransaction) save(r.transaction!);
/// ```
class KoinEngine {
  KoinEngine();

  /// Parses one SMS into a transaction, or a rejection (optionally carrying a bill or balance snapshot).
  ParseResult parse(Sms sms) {
    final r = _parse(sms);
    if (r.$1 != null) {
      final d = r.$1!;
      _sanityCheckDate(d, sms.timestampMs);
      final (payee, payeeType) = displayPayee(d.merchant, d.vpa);
      return ParseResult.transaction(
        _freeze(d, txnId: smsKey(sms), payee: payee, payeeType: payeeType),
      );
    }
    final reason = r.$2!;
    final bank = r.$3;
    Bill? bill;
    BalanceSnapshot? balance;
    if (reason == RejectionReason.reminderDue ||
        reason == RejectionReason.balanceInfo) {
      final text = normalize(sms.body);
      final b = findBank(sms.sender);
      if (reason == RejectionReason.reminderDue) {
        bill = parseBill(
          text,
          b?.name,
          sms.sender,
          timestampMs: sms.timestampMs,
          body: sms.body,
          smsId: sms.smsId,
        );
      } else {
        balance = _balanceSnapshot(text, b, senderParts(sms.sender).$1, sms);
      }
    }
    return ParseResult.rejected(
      Rejection(reason, bank: bank),
      bill: bill,
      balance: balance,
    );
  }

  /// Dedupes [incoming] together with [existing] (already stored, e.g. the last 7 days), fixes account banks
  /// for UPI-app SMS, and links self-transfers between own accounts.
  ReconcileResult reconcile(
    List<KoinTransaction> incoming, {
    List<KoinTransaction> existing = const [],
    Set<String> ownNames = const {},
  }) => batch.dedupe(
    batch.resolveAccountBanks([...existing, ...incoming]),
    ownNames: ownNames,
  );

  /// Category for a transaction: user rules > learned payee map > keywords > defaults.
  String categorize(
    KoinTransaction t, {
    List<UserRule> rules = const [],
    Map<String, String> learned = const {},
  }) => Categorizer(rules: rules, learned: learned).categorize(t);

  /// Every balance the transactions reported, oldest first.
  List<BalanceSnapshot> balances(List<KoinTransaction> txns) =>
      batch.balanceSnapshots(txns);
}

/// Bumped whenever parsing output can change (new or fixed templates, payee or category rules).
/// The app re-parses stored SMS once when it sees a new value.
///
/// History: 1 = first Dart port; 2 = IOB "Debited from SB-" form.
const koinEngineVersion = 2;

/// Stable id for an SMS: the same message re-scanned from the inbox always gets the same id.
String smsKey(Sms sms) {
  final core = senderParts(sms.sender).$1;
  return sha1
      .convert(utf8.encode('$core|${normalize(sms.body)}|${sms.timestampMs}'))
      .toString()
      .substring(0, 16);
}

Bank? findBank(String sender) {
  final core = senderParts(sender).$1;
  if (nonBankSenders.hasMatch(core)) return null;
  for (final b in registry) {
    if (b.canHandle(core)) return b;
  }
  return null;
}

Draft _fromTemplate(Template t, Bank bank, RegExpMatch m, Sms sms) {
  final g = <String, Object?>{
    for (final n in m.groupNames)
      if (m.namedGroup(n) != null) n: m.namedGroup(n),
  };
  g.putIfAbsent('channel', () => t.channel);
  g['type'] = t.type;
  final post = t.post;
  final gg = post == null ? g : post(g);
  String? s(String k) => gg[k] as String?;
  var cp = s('cp');
  var vpa = s('vpa');
  if (cp != null &&
      cp.isNotEmpty &&
      cp.contains('@') &&
      (vpa == null || vpa.isEmpty)) {
    vpa = cp;
    cp = null;
  }
  cp = cp != null && cp.isNotEmpty
      ? stripChars(cp.replaceAll(_spaces, ' '), ' ._')
      : null;
  final txnDate = isoDate(s('date'), s('time'));
  final acct = lastN(s('acct') ?? '', 4);
  return Draft(
      amount: toDecimal(s('amt'))!,
      type: gg['type']! as TxnType,
      bankName: bank.name,
      sender: sms.sender,
      smsBody: sms.body,
      timestampMs: sms.timestampMs,
    )
    ..merchant = cp == null || cp.isEmpty ? null : cp
    ..vpa = vpa
    ..reference = s('ref')
    ..refPartial = gg['ref_partial'] == true
    ..accountLast4 = acct.isEmpty ? null : acct
    ..toAccount = s('to')
    ..balance = toDecimal(s('bal'))
    ..available = toDecimal(s('avl'))
    ..creditLimit = toDecimal(s('lim'))
    ..isFromCard = t.isCard
    ..channel = s('channel')
    ..txnDate = txnDate ?? msToIso(sms.timestampMs)
    ..dateSource = txnDate != null ? 'body' : 'sms_timestamp'
    ..template = t.id
    ..confidence100 = 100
    ..smsId = sms.smsId;
}

/// Banks occasionally print a wrong date (HDFC sent '28/12/26' for 28-Dec-2025). If the body date is more than
/// 7 days away from when the SMS arrived, trust the SMS timestamp and flag it.
void _sanityCheckDate(Draft d, int tsMs) {
  if (tsMs == 0 ||
      d.txnDate == null ||
      d.txnDate!.isEmpty ||
      d.dateSource != 'body') {
    return;
  }
  final body = DateTime.tryParse(slice(d.txnDate!, 0, 10));
  if (body == null) return;
  final recv = istFromMs(tsMs);
  final bodyDay = DateTime.utc(body.year, body.month, body.day);
  final recvDay = DateTime.utc(recv.year, recv.month, recv.day);
  if (bodyDay.difference(recvDay).inDays.abs() > 7) {
    d.txnDate = isoSeconds(recv);
    d.dateSource = 'sms_timestamp_body_date_implausible';
  }
}

BalanceSnapshot? _balanceSnapshot(
  String text,
  Bank? bank,
  String core,
  Sms sms,
) {
  var balM = generic.balance.firstMatch(text);
  final limM = generic.limit.firstMatch(text);
  balM ??= _looseBal.firstMatch(
    text,
  ); // "available balance in your A/c XX1234 is Rs.9,000.00"
  if (balM == null && limM == null) return null;
  final am = generic.account.firstMatch(text);
  final acct = am == null ? null : lastN(am.group(1)!, 4);
  final bal = balM != null && !(limM != null && limM.start == balM.start)
      ? toDecimal(balM.group(1))
      : null;
  final lim = limM != null ? toDecimal(limM.group(1)) : null;
  return BalanceSnapshot(
    bank: bank?.name ?? core,
    accountLast4: acct,
    asOf: msToIso(sms.timestampMs) ?? findDate(text),
    balance: bal == null ? null : Money(bal.minor),
    creditLimit: lim == null ? null : Money(lim.minor),
    source: 'balance_sms',
    smsId: sms.smsId,
  );
}

/// (draft, rejectionReason, bankNameForRejection).
(Draft?, RejectionReason?, String?) _parse(Sms sms) {
  final body = sms.body;
  if (body.length > maxBody || pyStrip(body).isEmpty) {
    return (null, RejectionReason.emptyOrOversized, null);
  }
  var text = normalize(body);
  final (core, suffix) = senderParts(sms.sender);
  final bank = findBank(sms.sender);

  // 1. exact bank templates
  if (bank != null) {
    for (final t in bank.templates) {
      final m = fullMatch(t.regex, text);
      if (m != null) return (_fromTemplate(t, bank, m, sms), null, null);
    }
  }

  (Draft?, RejectionReason?, String?) reject(RejectionReason r) =>
      (null, r, bank?.name);

  // 2. sender-level gates
  if (advisorySenders.any(core.contains)) {
    return reject(RejectionReason.advisory);
  }
  if (nonBankSenders.hasMatch(core)) {
    return reject(RejectionReason.nonBankSender);
  }
  if (isPersonalNumber(sms.sender)) {
    return reject(RejectionReason.personalSender);
  }
  if (suffix == 'P') return reject(RejectionReason.promotionalSender);
  if (suffix == 'G') return reject(RejectionReason.governmentSender);

  // 3. content filter (a trailing marketing sentence on a real alert is ignored)
  text = text.replaceAll(_unglue, ' '); // "Rs 1,61,300received" -> spaced
  text = stripPromoTail(text);
  final reason = classifyNonTransaction(text);
  if (reason != null) return reject(RejectionReason.fromWire(reason));

  // 4. generic extractor (known bank, or any money-looking SMS from an alphanumeric sender)
  final moneyLike =
      _moneyish.hasMatch(text) ||
      generic.money.hasMatch(text) ||
      generic.moneyAfter.hasMatch(text) ||
      generic.findFx(text) != null;
  if (!moneyLike && !_debitedCredited.hasMatch(text)) {
    return reject(RejectionReason.noAmount);
  }
  final d = generic.extract(
    text,
    bank?.name ?? core,
    sms.sender,
    sms.timestampMs,
  );
  if (d == null) return reject(RejectionReason.unrecognized);
  d.smsBody = body;
  d.smsId = sms.smsId;
  if (bank == null) d.confidence100 -= 20; // unknown sender: suggestion only
  if (d.txnDate == null || d.txnDate!.isEmpty) {
    d.txnDate = msToIso(sms.timestampMs);
    d.dateSource = 'sms_timestamp';
  }
  return (d, null, null);
}

KoinTransaction _freeze(
  Draft d, {
  required String txnId,
  String? payee,
  PayeeType payeeType = PayeeType.unknown,
}) {
  Money? m(Dec? v) => v == null ? null : Money(v.minor, d.currency);
  return KoinTransaction(
    txnId: txnId,
    direction: d.type == TxnType.income
        ? TxnDirection.credit
        : TxnDirection.debit,
    type: d.type,
    amount: Money(d.amount.minor, d.currency),
    bank: d.bankName,
    sender: d.sender,
    smsBody: d.smsBody,
    smsTimestampMs: d.timestampMs,
    txnDate: d.txnDate,
    accountLast4: d.accountLast4,
    toAccount: d.toAccount,
    payee: payee,
    payeeType: payeeType,
    merchantRaw: d.merchant,
    vpa: d.vpa,
    reference: d.reference,
    refPartial: d.refPartial,
    balance: m(d.balance),
    available: m(d.available),
    creditLimit: m(d.creditLimit),
    channel: d.channel,
    isFromCard: d.isFromCard,
    dateSource: d.dateSource,
    confidence: d.confidence100 / 100,
    template: d.template,
    smsId: d.smsId,
  );
}
