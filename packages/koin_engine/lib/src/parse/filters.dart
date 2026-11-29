/// Port of `filters.py`: non-transaction classification.
///
/// Runs after bank templates (which are exact and win) and before the generic extractor.
///  * failed/declined debits are rejected, but
///  * a *reversal credit* of a failed payment is real money in and is kept.
library;

import '../text/py.dart';

RegExp _ci(String p) => pyRe(p, i: true);

/// Money actually moved back to the user -> never reject as "failed".
final _reversalCredit = _ci(
  r'\b(?:has been|have been|was|were|is|got)\s+(?:reversed|refunded)\b|\breversal of\b|\bcredited back\b|'
  r'\brefund(?:ed)? (?:of|to)\b|\breversed (?:in|to) your\b|\bcredited\b.*\breversal\b',
);

final List<(String, RegExp)> _rules = [
  (
    'otp',
    _ci(
      r'\bOTP\b|one[\s-]?time password|verification code|\bcode is\b|use \d{4,8} to\b|share this code',
    ),
  ),
  (
    'transfer_confirmation',
    _ci(
      r'(?:money transfer|NEFT|IMPS|RTGS)\b.*\b(?:has been|is) credited to (?!your\b)|'
      r'\bcredited to (?:the )?beneficiary\b|\bcredited to A/c\b.*\bof\b.*\bfrom your A/c\b|'
      r'\b(?:has been |been )?received from your\b.*\bA/c\b',
    ),
  ),
  (
    'bounced',
    _ci(
      r'\breturned unpaid\b|\bbounced\b|\bdishono(?:u)?red\b|\bunpaid amount\b',
    ),
  ),
  (
    'collect_request',
    _ci(
      r'has requested money|requested money from you|collect request|payment request|requesting payment|request to pay|has requested (?:rs|inr|₹)',
    ),
  ),
  (
    'failed',
    _ci(
      r'\b(?:failed|declined|unsuccessful|could not be (?:processed|completed)|was not (?:processed|successful)|rejected)\b|'
      r'\b(?:has |have )?not (?:been )?debited\b',
    ),
  ),
  (
    'balance_info',
    _ci(
      r'^(?!.*\b(?:debited|credited|withdrawn|spent|sent|received|deposited)\b).*\b(?:available|avl|account) balance\b.*\bis\b',
    ),
  ),
  (
    'pending',
    _ci(
      r'\b(?:has timed out|timed out|is pending|in progress|status in transaction|being processed)\b',
    ),
  ),
  (
    'future_debit',
    _ci(
      r'\b(?:will|shall|to) be (?:auto[\s-]?)?(?:debited|deducted|charged|credited)\b|\bupcoming (?:auto ?pay|mandate)\b|\bmandate (?:set|created|is successfully created)\b|\bmandate\b.{0,60}\b(?:created|set up|registered|activated)\b|AutoPay Active|'
      r'\b(?:debit|credit|kat|jama) (?:honge|hoga|hogi|ho jayenge|ho jayega)\b|\bkat(?:enge|ega)\b',
    ),
  ),
  (
    'reminder_due',
    _ci(
      r'\b(?:is|are) due\b|\bdue on\b|\bdue date\b|\bamount due\b|\bmin(?:imum)? (?:amount )?due\b|\bstatement (?:for|is|has been) generated|\bbill (?:alert|generated|is generated)\b|\boverdue\b|\bpay (?:now|instantly|before)\b',
    ),
  ),
  (
    'emi_or_conversion',
    _ci(
      r'converted to \d+ months EMI|convert (?:it |your )?.*\binto (?:easy )?EMIs?\b|SmartEMI',
    ),
  ),
  (
    'blocked_not_debited',
    _ci(
      r'\bASBA\b|\bis blocked in your\b|\bblocked for IPO\b|\bamount (?:has been )?blocked\b',
    ),
  ),
  (
    'reward_points',
    _ci(r'reward points|cashpoints credited|supercoins|coins credited'),
  ),
  (
    'advisory',
    _ci(
      r'-RBI\b|\bRBI\s*(?:Says|kehta)|\bbeware\b|\bscammers?\b|never (?:install|share)|cyber fraud|digital arrest|do not (?:share|disclose)',
    ),
  ),
  (
    'promo',
    _ci(
      r'\boffer\b|\bupto (?:rs|inr|₹)|\bup to \d+%|% off\b|\bpre-?approved\b|\bloan\b.*\b(?:apply|avail|eligible|offer)|\bcashback (?:offer|of)\b|'
      r'\bget (?:cashback|flat)\b|\bvoucher\b|\bapply now\b|lifetime free|\bcongratulations\b|\bwin\b|\bearn up to\b|\bclick\b|'
      r'\bsave up to\b|\bexplore\b|\bavail (?:our|now)\b|\blimit (?:has been )?(?:increased|enhanced)\b|\bdownload\b',
    ),
  ),
  (
    'service_alert',
    _ci(
      r'\blog(?:ged)? ?in\b|\blogin\b|\bpassword\b|\b[MI]?PIN\b|\bregist(?:ered|ration)\b|\bwelcome\b|\bmaintenance\b|\bunavailable\b|\bregret\b|'
      r'\bpayee\b.*\badded|added/modified a payee|\bE-?Mail\b|\bmobile (?:number|no)\b|\bAadhaar\b|\bKYC\b|\bnominee\b|\bdevice\b|\bupdated\b|'
      r'\btokenis|\bbalance enquiry\b|\bfree (?:txns?|transactions)\b|\bbirthday\b|\bapplication\b|\btip\b|\blimit\b.*\b(?:set|modified|enabled)\b|\b(?:enabled|disabled)\b.*\blimit\b|\bnew limit\b|'
      r'\bchargeable\b|\bcharges applicable\b|\blinking your account\b',
    ),
  ),
];

final _moneyMoved = _ci(
  r'\b(?:debited|credited|sent|spent|withdrawn|withdrawal|deposited|received|paid|transferred|dr\.?|cr\.?|charged|'
  r'executed|placed|successful|thank you for availing|used|txn of|transaction of)\b',
);
final _amount = _ci(r'(?:rs\.?|inr|₹|rupees|usd|eur|aed|\$)\s*\d');

// A trailing marketing sentence on a real alert ("… Avl Bal Rs.540. Earn 2X reward points on weekend spends.").
final _sentenceSplit = RegExp(r'(?<=[.!?])\s+(?=[A-Z])');
final _promoSentence = _ci(
  r'\b(?:earn|get|win|enjoy|reward points?|cashback|offers?|click|download|apply|shop|upgrade|explore|refer|'
  r'pre-?approved|congratulations|voucher)\b',
);

/// Drops trailing promo sentences when what remains still reports money moving. A standalone promo is untouched.
String stripPromoTail(String text) {
  var parts = text.split(_sentenceSplit);
  while (parts.length > 1 && _promoSentence.hasMatch(parts.last)) {
    final head = parts.sublist(0, parts.length - 1).join(' ');
    if (!(_moneyMoved.hasMatch(head) && _amount.hasMatch(head))) break;
    parts = parts.sublist(0, parts.length - 1);
  }
  return parts.join(' ');
}

final _creditedWord = _ci(r'\bcredited\b|\breversed\b|\brefunded\b');
final _futureRefund = _ci(
  r'\bwill be (?:reversed|refunded|credited)\b|\brefund (?:initiated|will)\b',
);
final _promoInsideAlert = _ci(
  r'\b(?:get|win|earn|claim|upto|up to)\b.*(?:rs\.?|inr|₹)\s*\d|\bwill be\b|\bchargeable\b',
);

/// Returns a rejection reason (wire name), or null if the SMS may be a transaction.
String? classifyNonTransaction(String text) {
  if (_reversalCredit.hasMatch(text) && _creditedWord.hasMatch(text)) {
    // money came back: parse it (as income) rather than drop it with the failure wording
    if (!_futureRefund.hasMatch(text)) return null;
  }
  for (final (reason, rx) in _rules) {
    if (rx.hasMatch(text)) {
      // Promo/service wording inside a genuine debit/credit alert should not void it.
      if ((reason == 'promo' ||
              reason == 'service_alert' ||
              reason == 'advisory') &&
          _moneyMoved.hasMatch(text) &&
          _amount.hasMatch(text)) {
        if (!_promoInsideAlert.hasMatch(text)) continue;
      }
      return reason;
    }
  }
  return null;
}
