"""Non-transaction classification.

Runs after bank templates (which are exact and win) and before the generic extractor.
Fixes two PennyWise/kharcha failure modes:
  * failed/declined debits must be rejected (PennyWise books them as spends), but
  * a *reversal credit* of a failed payment is real money in (kharcha drops it).
"""
from __future__ import annotations

import re
from typing import Optional

I = re.I

# Money actually moved back to the user -> never reject as "failed".
REVERSAL_CREDIT = re.compile(
    r"\b(?:has been|have been|was|were|is|got)\s+(?:reversed|refunded)\b|\breversal of\b|\bcredited back\b|"
    r"\brefund(?:ed)? (?:of|to)\b|\breversed (?:in|to) your\b|\bcredited\b.*\breversal\b",
    I,
)

RULES: list[tuple[str, re.Pattern]] = [
    ("otp", re.compile(r"\bOTP\b|one[\s-]?time password|verification code|\bcode is\b|use \d{4,8} to\b|share this code", I)),
    # Outgoing-transfer confirmation phrased as "credited to <beneficiary>": the real debit SMS is separate.
    ("transfer_confirmation", re.compile(r"(?:money transfer|NEFT|IMPS|RTGS)\b.*\b(?:has been|is) credited to (?!your\b)|"
                                         r"\bcredited to (?:the )?beneficiary\b|\bcredited to A/c\b.*\bof\b.*\bfrom your A/c\b|"
                                         r"\b(?:has been |been )?received from your\b.*\bA/c\b", I)),
    ("bounced", re.compile(r"\breturned unpaid\b|\bbounced\b|\bdishono(?:u)?red\b|\bunpaid amount\b", I)),
    ("collect_request", re.compile(r"has requested money|requested money from you|collect request|payment request|requesting payment|request to pay|has requested (?:rs|inr|₹)", I)),
    ("failed", re.compile(r"\b(?:failed|declined|unsuccessful|could not be (?:processed|completed)|was not (?:processed|successful)|rejected)\b|"
                          r"\b(?:has |have )?not (?:been )?debited\b", I)),
    ("balance_info", re.compile(r"^(?!.*\b(?:debited|credited|withdrawn|spent|sent|received|deposited)\b).*\b(?:available|avl|account) balance\b.*\bis\b", I)),
    ("pending", re.compile(r"\b(?:has timed out|timed out|is pending|in progress|status in transaction|being processed)\b", I)),
    ("future_debit", re.compile(r"\b(?:will|shall|to) be (?:auto[\s-]?)?(?:debited|deducted|charged|credited)\b|\bupcoming (?:auto ?pay|mandate)\b|\bmandate (?:set|created|is successfully created)\b|\bmandate\b.{0,60}\b(?:created|set up|registered|activated)\b|AutoPay Active|"
                                r"\b(?:debit|credit|kat|jama) (?:honge|hoga|hogi|ho jayenge|ho jayega)\b|\bkat(?:enge|ega)\b", I)),
    ("reminder_due", re.compile(r"\b(?:is|are) due\b|\bdue on\b|\bdue date\b|\bamount due\b|\bmin(?:imum)? (?:amount )?due\b|\bstatement (?:for|is|has been) generated|\bbill (?:alert|generated|is generated)\b|\boverdue\b|\bpay (?:now|instantly|before)\b", I)),
    ("emi_or_conversion", re.compile(r"converted to \d+ months EMI|convert (?:it |your )?.*\binto (?:easy )?EMIs?\b|SmartEMI", I)),
    ("blocked_not_debited", re.compile(r"\bASBA\b|\bis blocked in your\b|\bblocked for IPO\b|\bamount (?:has been )?blocked\b", I)),
    ("reward_points", re.compile(r"reward points|cashpoints credited|supercoins|coins credited", I)),
    ("advisory", re.compile(r"-RBI\b|\bRBI\s*(?:Says|kehta)|\bbeware\b|\bscammers?\b|never (?:install|share)|cyber fraud|digital arrest|do not (?:share|disclose)", I)),
    ("promo", re.compile(r"\boffer\b|\bupto (?:rs|inr|₹)|\bup to \d+%|% off\b|\bpre-?approved\b|\bloan\b.*\b(?:apply|avail|eligible|offer)|\bcashback (?:offer|of)\b|"
                         r"\bget (?:cashback|flat)\b|\bvoucher\b|\bapply now\b|lifetime free|\bcongratulations\b|\bwin\b|\bearn up to\b|\bclick\b|"
                         r"\bsave up to\b|\bexplore\b|\bavail (?:our|now)\b|\blimit (?:has been )?(?:increased|enhanced)\b|\bdownload\b", I)),
    ("service_alert", re.compile(r"\blog(?:ged)? ?in\b|\blogin\b|\bpassword\b|\b[MI]?PIN\b|\bregist(?:ered|ration)\b|\bwelcome\b|\bmaintenance\b|\bunavailable\b|\bregret\b|"
                                 r"\bpayee\b.*\badded|added/modified a payee|\bE-?Mail\b|\bmobile (?:number|no)\b|\bAadhaar\b|\bKYC\b|\bnominee\b|\bdevice\b|\bupdated\b|"
                                 r"\btokenis|\bbalance enquiry\b|\bfree (?:txns?|transactions)\b|\bbirthday\b|\bapplication\b|\btip\b|\blimit\b.*\b(?:set|modified|enabled)\b|\b(?:enabled|disabled)\b.*\blimit\b|\bnew limit\b|"
                                 r"\bchargeable\b|\bcharges applicable\b|\blinking your account\b", I)),
]

_MONEY_MOVED = re.compile(r"\b(?:debited|credited|sent|spent|withdrawn|withdrawal|deposited|received|paid|transferred|dr\.?|cr\.?|charged|"
                          r"executed|placed|successful|thank you for availing|used|txn of|transaction of)\b", I)
_AMOUNT = re.compile(r"(?:rs\.?|inr|₹|rupees|usd|eur|aed|\$)\s*\d", I)

# A trailing marketing sentence on a real alert ("… Avl Bal Rs.540. Earn 2X reward points on weekend spends.").
_SENTENCE_SPLIT = re.compile(r"(?<=[.!?])\s+(?=[A-Z])")
_PROMO_SENTENCE = re.compile(r"\b(?:earn|get|win|enjoy|reward points?|cashback|offers?|click|download|apply|shop|upgrade|explore|refer|"
                             r"pre-?approved|congratulations|voucher)\b", I)


def strip_promo_tail(text: str) -> str:
    """Drop trailing promo sentences when what remains still reports money moving. A standalone promo is untouched."""
    parts = _SENTENCE_SPLIT.split(text)
    while len(parts) > 1 and _PROMO_SENTENCE.search(parts[-1]):
        head = " ".join(parts[:-1])
        if not (_MONEY_MOVED.search(head) and _AMOUNT.search(head)):
            break
        parts = parts[:-1]
    return " ".join(parts)


def classify_non_transaction(text: str) -> Optional[str]:
    """Return a rejection reason, or None if the SMS may be a transaction."""
    if REVERSAL_CREDIT.search(text) and re.search(r"\bcredited\b|\breversed\b|\brefunded\b", text, I):
        # money came back: parse it (as income) rather than drop it with the failure wording
        if not re.search(r"\bwill be (?:reversed|refunded|credited)\b|\brefund (?:initiated|will)\b", text, I):
            return None
    for reason, rx in RULES:
        if rx.search(text):
            # Promo/service wording inside a genuine debit/credit alert should not void it.
            if reason in ("promo", "service_alert", "advisory") and _MONEY_MOVED.search(text) and _AMOUNT.search(text):
                if not re.search(r"\b(?:get|win|earn|claim|upto|up to)\b.*(?:rs\.?|inr|₹)\s*\d|\bwill be\b|\bchargeable\b", text, I):
                    continue
            return reason
    return None
