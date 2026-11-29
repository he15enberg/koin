/// Port of `bills.py`: bill / due reminders read from SMS (rejected as transactions, but kept as reminders).
///
///     "Amount Due Rs.2500 on HDFC Bank Credit Card 4455. Pay instantly by 20/OCT/2025 via PayZapp"
///       -> credit_card, biller "HDFC Bank Credit Card", due 2500, card 4455, due date 2025-10-20
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/bill.dart';
import '../models/enums.dart';
import '../models/money.dart';
import '../text/decimal.dart';
import '../text/py.dart';
import '../text/text.dart';
import 'generic.dart' show num;
import 'payee.dart' show brandOf, titleCase;

RegExp _ci(String p) => pyRe(p, i: true);

/// Case-insensitive literal without a global flag (Python's scoped `(?i:…)`): 'emi' -> '[Ee][Mm][Ii]'.
String _anyCase(String w) => w.split('').map((c) {
  final l = c.toLowerCase(), u = c.toUpperCase();
  return l == u ? RegExp.escape(c) : '[$u$l]';
}).join();

const _optCur = r'(?:rs\.?|inr|₹)?\s*\.?\s*';
final _amtLabelled = _ci(
  r'(?:total\s+(?:amount\s+)?(?:due\s+)?of|total\s+(?:amount\s+)?due|amount\s+due|amt\s+due|total\s+dues?|outstanding(?:\s+amount)?|'
  r'bill\s+amount|payment\s+due|due\s+amount|premium(?:\s+amount)?|emi(?:\s+amount)?|bill|emi\s+payment)'
  '\\s*(?:is|of|:|-|for)?\\s*$_optCur$num',
);
final _amtDueAfter = _ci(
  '(?:rs\\.?|inr|₹)\\s*\\.?\\s*$num[^.]{0,40}?\\b(?:is|are|will be)?\\s*(?:due|payable|outstanding)\\b',
);
final _minDue = _ci(
  'min(?:imum)?\\.?\\s*(?:amount\\s*)?(?:due|amt|payable|of)\\s*(?:is|of|:|-)?\\s*$_optCur$num',
);
final _dateCue = _ci(
  r'\b(?:due\s*(?:date|on|by)?|payable\s*(?:by|on|before)|pay\s+(?:\w+\s+)?(?:by|before)|on\s+or\s+before|before|by)\s*:?\s*',
);
final _last4 = _ci(
  r'(?:card|a/c|account|loan|policy|ending(?:\s+with)?)\s*(?:no\.?|number|ending)?\s*[:\-]?\s*(?:[xX*•]+[\s\-]*)?(\d{4,})\b',
);
final _cardBank = _ci(
  r'\b((?!(?:your|on|the|my|of|a)\b)[A-Za-z]+(?: (?!(?:bank)\b)[A-Za-z]+){0,2} Bank)\s+Credit\s*Card',
);
final _biller = RegExp(
  '(?:^|${_anyCase('reminder:')}\\s*|${_anyCase('your')}\\s+)([A-Z][A-Za-z0-9 &.\\-]{1,40}?)\\s+(?:\\(\\d+\\)\\s+)?'
  '(?:${_anyCase('bill')}|${_anyCase('emi')}|${_anyCase('premium')})\\b',
);
final _notABill = _ci(
  r'\bkyc\b|\bre-kyc\b|\bpan\b.*\blink|\bnominee\b|\bdocument',
);
final _minBefore = _ci(r'min(?:imum)?\.?\s*(?:amount\s*)?(?:of\s*)?$');
final _billerPrefix = _ci(r'^(?:your|dear customer,?)\s+');

final List<(BillKind, RegExp)> _kinds = [
  (
    BillKind.creditCard,
    _ci(r'credit\s*card|\bcard\s+(?:ending|no|xx|x+\d|\*+)|statement for card'),
  ),
  (BillKind.loan, _ci(r'\bemi\b|\bloan\b')),
  (BillKind.insurance, _ci(r'\bpremium\b|\bpolicy\b|\binsurance\b')),
  (
    BillKind.telecom,
    _ci(
      r'postpaid|broadband|fiber|fibre|\bdth\b|airtel|\bjio\b|vodafone|\bvi\b|bsnl|tata play|recharge',
    ),
  ),
  (
    BillKind.utility,
    _ci(
      r'electricity|\beb\b|tneb|tangedco|bescom|power|water|jal board|\bgas\b|\blpg\b|bbps|biller|municipal|property tax',
    ),
  ),
];

String? _amount(String text) {
  for (final rx in [_amtLabelled, _amtDueAfter]) {
    for (final m in rx.allMatches(text)) {
      if (_minBefore.hasMatch(slice(text, m.start - 14, m.start))) {
        continue; // that's the minimum, not the total
      }
      final d = toDecimal(m.group(1));
      if (d != null && d.unscaled != BigInt.zero) return m.group(1);
    }
  }
  return null;
}

String? _dueDate(String text) {
  for (final m in _dateCue.allMatches(text)) {
    final d = findDate(slice(text, m.end, m.end + 30));
    if (d != null) return d.substring(0, 10);
  }
  return null;
}

/// Python `parse_bill()`.
Bill? parseBill(
  String text,
  String? bankName,
  String sender, {
  int timestampMs = 0,
  String body = '',
  String? smsId,
}) {
  if (_notABill.hasMatch(text)) return null;
  final amt = _amount(text);
  if (amt == null) return null;
  final kind = _kinds
      .firstWhere(
        (k) => k.$2.hasMatch(text),
        orElse: () => (BillKind.other, RegExp('')),
      )
      .$1;
  final lm = _last4.firstMatch(text);
  final last4 = lm == null ? null : lastN(lm.group(1)!, 4);
  String biller;
  if (kind == BillKind.creditCard) {
    final bm = _cardBank.firstMatch(text);
    biller = bankName != null
        ? '$bankName Credit Card'
        : (bm != null ? '${bm.group(1)} Credit Card' : 'Credit Card');
  } else {
    final nm = _biller.firstMatch(text);
    String? name = nm == null
        ? null
        : pyStrip(nm.group(1)!).replaceFirst(_billerPrefix, '');
    if (name != null &&
        const [
          'your',
          'the',
          'this',
          'a',
          'dear customer',
        ].contains(name.toLowerCase())) {
      name = null;
    }
    biller =
        (name != null && name.isNotEmpty ? titleCase(name) : null) ??
        brandOf(text) ??
        bankName ??
        sender;
  }
  final mn = _minDue.firstMatch(text);
  final due = _dueDate(text);
  final amountDue = toDecimal(amt)!;
  final minDue = mn == null ? null : toDecimal(mn.group(1));
  final key = '$biller|${last4 ?? 'None'}|$amountDue|${due ?? 'None'}'
      .toLowerCase();
  return Bill(
    billId: sha1.convert(utf8.encode(key)).toString().substring(0, 16),
    kind: kind,
    biller: biller,
    amountDue: Money(amountDue.minor),
    minDue: minDue == null ? null : Money(minDue.minor),
    dueDate: due,
    accountLast4: last4,
    sender: sender,
    smsBody: body.isNotEmpty ? body : text,
    timestampMs: timestampMs,
    smsId: smsId,
  );
}
