"""Bill / due reminders read from SMS.

These SMS are not transactions (nothing has moved), so the filter rejects them as `reminder_due`.
parse_bill() still reads what the app needs to remind the user:

    "Amount Due Rs.2500 on HDFC Bank Credit Card 4455. Pay instantly by 20/OCT/2025 via PayZapp"
      -> credit_card, biller "HDFC Bank Credit Card", due 2500, card 4455, due date 2025-10-20
"""
from __future__ import annotations

import hashlib
import re
from typing import Optional

from .generic import NUM
from .models import BillDue
from .text import find_date, to_decimal

I = re.I
_OPT_CUR = r"(?:rs\.?|inr|₹)?\s*\.?\s*"
_AMT_LABELLED = re.compile(
    r"(?:total\s+(?:amount\s+)?(?:due\s+)?of|total\s+(?:amount\s+)?due|amount\s+due|amt\s+due|total\s+dues?|outstanding(?:\s+amount)?|"
    r"bill\s+amount|payment\s+due|due\s+amount|premium(?:\s+amount)?|emi(?:\s+amount)?|bill|emi\s+payment)"
    r"\s*(?:is|of|:|-|for)?\s*" + _OPT_CUR + NUM, I)
_AMT_DUE_AFTER = re.compile(r"(?:rs\.?|inr|₹)\s*\.?\s*" + NUM + r"[^.]{0,40}?\b(?:is|are|will be)?\s*(?:due|payable|outstanding)\b", I)
_MIN_DUE = re.compile(r"min(?:imum)?\.?\s*(?:amount\s*)?(?:due|amt|payable|of)\s*(?:is|of|:|-)?\s*" + _OPT_CUR + NUM, I)
_DATE_CUE = re.compile(r"\b(?:due\s*(?:date|on|by)?|payable\s*(?:by|on|before)|pay\s+(?:\w+\s+)?(?:by|before)|on\s+or\s+before|before|by)\s*:?\s*", I)
_LAST4 = re.compile(r"(?:card|a/c|account|loan|policy|ending(?:\s+with)?)\s*(?:no\.?|number|ending)?\s*[:\-]?\s*(?:[xX*•]+[\s\-]*)?(\d{4,})\b", I)
_CARD_BANK = re.compile(r"\b((?!(?:your|on|the|my|of|a)\b)[A-Za-z]+(?: (?!(?:bank)\b)[A-Za-z]+){0,2} Bank)\s+Credit\s*Card", I)
_BILLER = re.compile(r"(?:^|(?i:reminder:)\s*|(?i:your)\s+)([A-Z][A-Za-z0-9 &.\-]{1,40}?)\s+(?:\(\d+\)\s+)?(?i:bill|emi|premium)\b")
_NOT_A_BILL = re.compile(r"\bkyc\b|\bre-kyc\b|\bpan\b.*\blink|\bnominee\b|\bdocument", I)

KINDS = [
    ("credit_card", re.compile(r"credit\s*card|\bcard\s+(?:ending|no|xx|x+\d|\*+)|statement for card", I)),
    ("loan", re.compile(r"\bemi\b|\bloan\b", I)),
    ("insurance", re.compile(r"\bpremium\b|\bpolicy\b|\binsurance\b", I)),
    ("telecom", re.compile(r"postpaid|broadband|fiber|fibre|\bdth\b|airtel|\bjio\b|vodafone|\bvi\b|bsnl|tata play|recharge", I)),
    ("utility", re.compile(r"electricity|\beb\b|tneb|tangedco|bescom|power|water|jal board|\bgas\b|\blpg\b|bbps|biller|municipal|property tax", I)),
]


def _amount(text: str) -> Optional[str]:
    for rx in (_AMT_LABELLED, _AMT_DUE_AFTER):
        for m in rx.finditer(text):
            before = text[max(0, m.start() - 14):m.start()]
            if re.search(r"min(?:imum)?\.?\s*(?:amount\s*)?(?:of\s*)?$", before, I):   # that's the minimum, not the total
                continue
            if to_decimal(m.group(1)):
                return m.group(1)
    return None


def _due_date(text: str) -> Optional[str]:
    for m in _DATE_CUE.finditer(text):
        d = find_date(text[m.end():m.end() + 30])
        if d:
            return d[:10]
    return None


def parse_bill(text: str, bank_name: Optional[str], sender: str, timestamp_ms: int = 0, body: str = "",
               sms_id: Optional[str] = None) -> Optional[BillDue]:
    if _NOT_A_BILL.search(text):
        return None
    amt = _amount(text)
    if amt is None:
        return None
    from .payee import _brand, _title
    kind = next((k for k, rx in KINDS if rx.search(text)), "other")
    m = _LAST4.search(text)
    last4 = m.group(1)[-4:] if m else None
    if kind == "credit_card":
        bm = _CARD_BANK.search(text)
        biller = f"{bank_name} Credit Card" if bank_name else (f"{bm.group(1)} Credit Card" if bm else "Credit Card")
    else:
        nm = _BILLER.search(text)
        name = re.sub(r"^(?:your|dear customer,?)\s+", "", nm.group(1).strip(), flags=I) if nm else None
        if name and name.lower() in ("your", "the", "this", "a", "dear customer"):
            name = None
        biller = (_title(name) if name else None) or _brand(text) or bank_name or sender
    mn = _MIN_DUE.search(text)
    due_date = _due_date(text)
    amount_due, min_due = to_decimal(amt), (to_decimal(mn.group(1)) if mn else None)
    key = f"{biller}|{last4}|{amount_due}|{due_date}".lower()
    return BillDue(kind=kind, biller=biller, amount_due=amount_due, due_date=due_date, sender=sender, sms_body=body or text,
                   timestamp_ms=timestamp_ms, min_due=min_due, account_last4=last4, sms_id=sms_id,
                   bill_id=hashlib.sha1(key.encode()).hexdigest()[:16])
