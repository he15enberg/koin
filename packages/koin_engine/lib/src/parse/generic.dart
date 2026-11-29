/// Port of `generic.py`: reads any Indian bank / UPI SMS that no template matched.
///
///  * footers ("Not you? Call 1800…", "SMS BLOCK …", URLs) are stripped before merchant extraction;
///  * amounts preceded by balance/limit labels are skipped; a bare contextual amount is preferred over a balance;
///  * available credit limit is kept separate from balance;
///  * investment keywords match whole words only.
library;

import '../models/enums.dart';
import '../text/decimal.dart';
import '../text/py.dart';
import '../text/text.dart';
import 'draft.dart';

RegExp _ci(String p) => pyRe(p, i: true);

const cur = r'(?:Rs\.?|INR|₹|Rupees)';
const num = r'(\d[\d,]*(?:\.\d{1,2})?|\.\d{1,2})';

final money = _ci('$cur\\s*\\.?\\s*$num');
final moneyAfter = _ci('$num\\s*(?:Rs\\.?|INR|₹|/-|rupees)');
final _contextAmount = _ci(
  r'\b(?:debited (?:by|for|with)|credited (?:by|with)|spent|paid|amount of|txn of|transaction of|transfer of|withdrawn|sent|deducted|'
  'payment of|refund of|reversal of|of)\\s+(?:$cur\\s*)?$num(?!\\s*%)',
);
final _balLabel = _ci(
  r'(?:\b(?:avl|avbl|avail|available|clr|clear|total|updated|net|ledger|closing|remaining|new|curr(?:ent)?)?\.?\s*'
  r'(?:bal(?:ance)?|amt)|acbal|avlbal|clrbal|avlbl amt)\s*(?:is|:|-|=)?\s*$',
);
final _limitLabel = _ci(
  r'\b(?:avl|avbl|avail|available)\.?\s*(?:credit\s*)?(?:limit|lmt)\s*(?:is|:|-)?\s*$',
);

final balance = _ci(
  r'(?:\b(?:avl|avbl|avail|available|clr|total|updated|net|ledger|closing|remaining|new)?\.?\s*bal(?:ance)?|\bacbal|\bavlbal|avlbl amt)'
  '\\s*(?:is|:|-|=)?\\s*(?:(?:$cur|USD|EUR|GBP|AED|SGD|NPR|\\\$)\\s*)?(-?\\d[\\d,]*(?:\\.\\d{1,2})?)',
);
final limit = _ci(
  '\\b(?:avl|avbl|avail|available)\\.?\\s*(?:credit\\s*)?(?:limit|lmt)\\s*(?:is|:|-)?\\s*(?:$cur\\s*)?(\\d[\\d,]*(?:\\.\\d{1,2})?)',
);

/// Python `$` (no MULTILINE) = end of string or just before a final newline.
const _pyEnd = r'(?=\n?$)';

final footer = _ci(
  '(?:\\bNot (?:you|u)\\b.*$_pyEnd|\\bIf not (?:done by )?(?:you|u)\\b.*$_pyEnd|\\bTo block\\b.*$_pyEnd|\\bSMS BLOCK\\b.*$_pyEnd|\\bCall \\+?\\d[\\d -]{6,}.*$_pyEnd|'
  '\\bcall-?\\s*\\d{7,}.*$_pyEnd|\\bIn case\\b.*$_pyEnd|\\bCheque deposits\\b.*$_pyEnd|https?://\\S+|\\b\\w+\\.(?:in|com)/\\S*|\\bT&Cs?\\b.*$_pyEnd)',
);

final _debitVerbs = _ci(
  r'\b(?:debited|debit|sent|spent|withdrawn|withdrawal|withdrew|paid|purchase[d]?|deducted|charged|transferred|dr\.?|trf to|used|'
  r'done a (?:transaction|tax/bill payment|payment)|top-up of|txn .{0,40} is successful)\b',
);
final _creditVerbs = _ci(
  r'\b(?:credited|credit alert|received|deposited|refund(?:ed)?|reversed|reversal|cr\.?|added to your|has (?:a )?credit|transferred to your)\b',
);
// Used only when no explicit debit/credit verb is present ("Payment Successful! INR 149 from A/c … to SWIGGY").
final _weakDebit = _ci(
  r'\b(?:(?:txn|transaction) of|payment successful|(?:is|was) successful|successful(?:ly)?|executed|processed|'
  r'made (?:on|at|using)|was used|thank you for availing|(?:card )?payment to)\b',
);
final _payeeReceived = _ci(
  r'\bhas received\b.{0,40}\bfrom your\b',
); // "<payee> has received Rs N from your A/c" = money out
final _reversedPassive = _ci(r'\b(?:has been|is|was|got) reversed\b');
final _incomeHint = _ci(
  r'\bcredited to your\b|\bcredited back\b|\btransferred to your\b|\brefund|\breversed|\breversal|\breceived from\b|\bdeposited in\b',
);
final _debitedFrom = _ci(r'\bdebited from\b');

final _vpa = RegExp(r'\b([a-zA-Z0-9][\w.\-]{1,}@[a-zA-Z][\w]{1,})\b');
final _ref = _ci(
  r'(?:UPI/(?=\d{6})|\b(?:UPI\s*Ref(?:erence)?\.?\s*(?:No|Number|ID)?|UPI|Ref(?:erence)?\.?\s*(?:No|Number|ID)?|Refno|UTR(?:\s*No)?|RRN|'
  r'Txn\.?\s*(?:No|ID|Ref)|Transaction\s*(?:No|Number|ID|Ref))\.?\s*[:#\-/]?\s*)([A-Z0-9]*\d[A-Z0-9]{3,})',
);
final _bareRef = RegExp(r'(?<![\d.,])(\d{12})(?![\d.,])');
final _refContext = _ci(r'ref|utr|upi|rrn|txn|imps|neft');
final account = _ci(
  r'\b(?:A/c|Acct|Account|AC|SB|CC|Card|Cards?\s+ending(?:\s+with)?|ending(?:\s+with)?)'
  r'(?:\s*(?:no|number|ending))?\.?\s*[:\-]?\s*(?:[xX*•.\-]+\s*)?(\d{2,6})\b',
);
final _maskedAccount = _ci(r'\b(?:bank|from|in)\s+[xX*]{2,}(\d{3,6})\b');
final _dateTail = RegExp(r'[/-]\d');

final _merchant = <RegExp>[
  _ci(r'@UPI_([A-Z][A-Z0-9 &.\-]+?)\s+\d{2}-\d{2}-\d{4}'),
  _ci(
    r"\bon \d{1,2}-[A-Za-z]{3}-\d{2,4} (?:on|at) ([A-Za-z0-9][A-Za-z0-9 &.'\-]{1,40}?)\s*(?:\.|$)",
  ),
  _ci('\\bfor payee\\s+(.+?)\\s+for\\s+$cur'),
  _ci(r'\bInfo:\s*(?:UPI/(?:DR|CR|P2A|P2M)?/?\d*/?)?([A-Za-z][^./]{1,40})'),
  _ci(
    r'\bUPI/(?:DR|CR|P2A|P2M|REV)?/?\d{6,}/([A-Za-z][A-Za-z0-9 &._\-]{1,40})',
  ),
  _ci(
    r'\bUPI/([A-Za-z][A-Za-z0-9 &.\-]{1,40})/',
  ), // "debited for UPI/SWIGGY/UPI"
  RegExp(
    r'\bfor\s+([A-Z][A-Z0-9 &.\-]{1,40}?)\s+(?:executed|processed)\b',
  ), // "AutoPay … for JIO FIBER executed"
  _ci(
    r'\b(?:NEFT|IMPS|RTGS)[-/]([A-Za-z][A-Za-z0-9 &.]{2,40}?)(?=[.,]|\s+(?:on|ref|bal|avl)\b|$)',
  ),
  _ci(
    r'\bdeposited in .{0,40}? for (?:[A-Z0-9]+-\s*)*(?:\d+\s*-\s*X*\d*\s*-\s*)?([A-Za-z][A-Za-z0-9 &.]+?(?:PRIVATE LIMITED|PVT LTD|LIMITED|LTD|LLP))',
  ),
  _ci(
    r"\b(?:at|to|trf to|transfer to|towards|paid to|sent to|by)\s+(?:VPA\s+)?\.*([A-Za-z@][A-Za-z0-9 &.'_@\-]{1,50}?)"
    r'(?=\s+(?:on|via|using|ref|refno|upi|utr|rrn|for|dated|avl|bal|txn|thru|through|from|is|was)\b|[.,;(]|\s+\d|$)',
  ),
  _ci(
    r"\bfrom\s+(?:VPA\s+)?([A-Za-z@][A-Za-z0-9 &.'_@\-]{1,50}?)(?=\s+(?:on|via|ref|upi|utr|credited|debited|\()|[.,;(]|$)",
  ),
];
final _notMerchant = _ci(
  r'^(?:your|you|a/?c|ac|acct|account|card|the|bank|sb|rs|inr|self|mobile|number)\b|'
  r'^(?:upi|ref|clearing|imps|neft|rtgs|nach|ach|ecs|autopay)$|^\W*$',
);
final _legalTail = _ci(
  r'\s+(?:PVT\.?\s*LTD\.?|PRIVATE LIMITED|LTD\.?|LIMITED)$',
);
final _digitsOnly = RegExp(r'^[\d\s+\-]+$');

final _investmentWords = _ci(
  r'\b(?:iccl|nsccl|indian clearing corporation|clearing corp(?:oration)?|groww|zerodha|upstox|kuvera|paytm money|etmoney|smallcase|angel one|'
  r'5paisa|mutual fund|sip|elss|ipo|folio|demat|nse|bse|cdsl|nsdl|sovereign gold|digital gold)\b',
);
final _loanWords = _ci(r'\b(?:loan|emi|housing finance|home loan)\b');

bool _skipLabel(String text, int start) {
  final before = slice(text, start - 28, start);
  return _balLabel.hasMatch(before) || _limitLabel.hasMatch(before);
}

final _fx = RegExp(
  r'(?:\b(USD|EUR|GBP|AED|SGD|AUD|CAD|JPY|CHF|THB|MYR|SAR|QAR|NPR|LKR|HKD)|(?:US)?(\$)|(€)|(£))\s*(\d[\d,]*(?:\.\d{1,2})?)(?![\d])',
);
const _symbol = {r'$': 'USD', '€': 'EUR', '£': 'GBP'};

/// (amount, currency, position) of the first foreign-currency amount, else null.
(Dec, String, int)? findFx(String text) {
  for (final m in _fx.allMatches(text)) {
    if (_skipLabel(text, m.start)) continue;
    final d = toDecimal(m.group(5));
    if (d != null && d.isPositive) {
      final code =
          m.group(1) ?? _symbol[m.group(2) ?? m.group(3) ?? m.group(4)]!;
      return (d, code, m.start);
    }
  }
  return null;
}

final _unit = _ci(r'\s*(lakhs?|lacs?|crores?)\b');

/// (amount, usedContextualFallback).
(Dec?, bool) findAmount(String text) {
  for (final rx in [money, moneyAfter]) {
    for (final m in rx.allMatches(text)) {
      if (_skipLabel(text, m.start)) continue;
      var d = toDecimal(m.group(1));
      if (d != null && d.isPositive) {
        final u = matchStart(_unit, text.substring(m.end));
        if (u != null) {
          // "Rs.1.5 lakh" -> 150000
          d = d.times(
            u.group(1)!.toLowerCase().startsWith('crore') ? 10000000 : 100000,
          );
        }
        return (d, false);
      }
    }
  }
  final m = _contextAmount.firstMatch(text);
  if (m != null) {
    final d = toDecimal(m.group(1));
    if (d != null && d.isPositive) return (d, true);
  }
  return (null, false);
}

TxnType? findDirection(String text) {
  if (_payeeReceived.hasMatch(text)) return TxnType.expense;
  final d = _debitVerbs.firstMatch(text), c = _creditVerbs.firstMatch(text);
  if (d == null && c == null && _weakDebit.hasMatch(text)) {
    return TxnType.expense;
  }
  if (d != null && c != null && _reversedPassive.hasMatch(text)) {
    return TxnType.income;
  }
  if (d != null && c != null) {
    // "debited from A/c and credited to vpa" -> the first verb describes the user's side
    if (_incomeHint.hasMatch(text) &&
        !_debitedFrom.hasMatch(text.substring(0, c.start))) {
      return TxnType.income;
    }
    return d.start < c.start ? TxnType.expense : TxnType.income;
  }
  if (d != null) return TxnType.expense;
  if (c != null) return TxnType.income;
  return null;
}

String? cleanMerchant(String raw) {
  var m = stripChars(raw.replaceAll(RegExp(r'\s+'), ' '), ' .,-_:;');
  m = m.replaceFirst(_legalTail, '');
  if (m.isEmpty || _notMerchant.hasMatch(m) || m.length < 2) return null;
  if (_digitsOnly.hasMatch(m)) return null; // phone numbers / account fragments
  return m;
}

final _cardWords = RegExp(
  r'\bcredit card\b|\bblock\s?p?cc\b|\bcard ending\b|\bdebit card\b|\bcard\s+[x*]+\d{3,4}',
);
final _cardBillPay = RegExp(
  r'\bcredit card (?:bill )?payment\b|\bpayment\b.*\bcredit card\b',
);
final _acWord = RegExp(r'\ba/c\b');
final _cardCredit = RegExp(r'\bcredit card\b|\bblock\s?p?cc\b|\bblkcc\b');
final _notCardSpend = RegExp(
  r'\bpayment\b.*\bcredit card\b|\bcredit card payment\b|\btowards\b.*\bcredit card\b|\bfrom .{0,20}a/c\b',
);
final _upiWord = RegExp(r'\bupi\b|@');

/// Port of `generic.extract()`.
Draft? extract(String text, String bankName, String sender, int timestampMs) {
  var (amount, contextual) = findAmount(text);
  var currency = 'INR';
  final fx = findFx(text);
  final inrPos = money.firstMatch(text);
  if (fx != null &&
      (amount == null ||
          contextual ||
          (inrPos != null && fx.$3 < inrPos.start))) {
    amount = fx.$1; // "USD 11.80 spent ... Avl Limit: INR 17,95,899.53"
    currency = fx.$2;
    contextual = false;
  }
  if (amount == null) return null;
  final stripped = pyStrip(text.replaceAll(footer, ''));
  final body = stripped.isEmpty ? text : stripped;
  final direction = findDirection(body);
  if (direction == null) return null;

  String? vpa = _vpa.firstMatch(body)?.group(1);
  String? merchant;
  for (final rx in _merchant) {
    final m = rx.firstMatch(body);
    if (m == null) continue;
    final cand = cleanMerchant(m.group(1)!);
    if (cand != null && cand.contains('@')) {
      vpa ??= cand;
      continue;
    }
    if (cand != null) {
      merchant = cand;
      break;
    }
  }

  String? ref;
  final rm = _ref.firstMatch(text);
  if (rm != null) {
    ref = rm.group(1);
  } else {
    final bm = _bareRef.firstMatch(text);
    if (bm != null &&
        _refContext.hasMatch(slice(text, bm.start - 30, bm.end + 30))) {
      ref = bm.group(1);
    }
  }

  String? acct;
  for (final m in account.allMatches(text)) {
    final tail = slice(text, m.end, m.end + 1);
    if ((tail == '/' || tail == '-') &&
        matchStart(_dateTail, text.substring(m.end)) != null) {
      continue; // a date
    }
    acct = lastN(m.group(1)!, 4);
    break;
  }
  if (acct == null) {
    final m = _maskedAccount.firstMatch(
      text,
    ); // "debited from HDFC Bank XX1001"
    acct = m == null ? null : lastN(m.group(1)!, 4);
  }

  final balM = balance.firstMatch(text);
  final limM = limit.firstMatch(text);
  Dec? bal = balM != null && !(limM != null && limM.start == balM.start)
      ? toDecimal(balM.group(1))
      : null;
  final lim = limM != null ? toDecimal(limM.group(1)) : null;

  final lower = text.toLowerCase();
  var isCard = _cardWords.hasMatch(lower);
  if (isCard && _cardBillPay.hasMatch(lower) && _acWord.hasMatch(lower)) {
    isCard =
        false; // a savings-account debit that pays a card bill is not a card transaction
  }
  var ttype = direction;
  final cardCredit = _cardCredit.hasMatch(lower) || (isCard && lim != null);
  if (direction == TxnType.expense &&
      cardCredit &&
      !_notCardSpend.hasMatch(lower)) {
    ttype = TxnType.creditCard;
  } else if (direction == TxnType.expense &&
      _investmentWords.hasMatch(text) &&
      !_loanWords.hasMatch(text)) {
    ttype = TxnType.investment;
  }

  final channel = _upiWord.hasMatch(lower)
      ? 'UPI'
      : lower.contains('atm')
      ? 'ATM'
      : lower.contains('neft')
      ? 'NEFT'
      : lower.contains('imps')
      ? 'IMPS'
      : isCard
      ? 'CARD'
      : null;
  if (bal != null &&
      bal.equalsValue(amount) &&
      balM != null &&
      balM.start < text.indexOf(amount.toString())) {
    bal = null;
  }

  var conf =
      50 +
      (acct != null ? 15 : 0) +
      (merchant != null || vpa != null ? 15 : 0) +
      (ref != null ? 10 : 0) +
      (bal != null ? 10 : 0);
  if (contextual) conf -= 10;
  if (conf > 95) conf = 95;

  return Draft(
      amount: amount,
      type: ttype,
      bankName: bankName,
      sender: sender,
      smsBody: text,
      timestampMs: timestampMs,
    )
    ..merchant = merchant
    ..vpa = vpa
    ..reference = ref
    ..accountLast4 = acct
    ..balance = bal
    ..creditLimit = lim
    ..isFromCard = isCard
    ..currency = currency
    ..channel = channel
    ..txnDate = findDate(text)
    ..template = 'GENERIC'
    ..confidence100 = conf;
}
