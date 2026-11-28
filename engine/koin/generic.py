"""Generic extractor: reads any Indian bank/UPI SMS no template matched.

Design choices (each fixes a defect seen in PennyWise or kharcha-core):
  * footers ("Not you? Call 1800…", "SMS BLOCK …", URLs) are stripped before merchant
    extraction, so helpline numbers never become merchants;
  * amounts preceded by balance/limit labels are skipped; a bare contextual amount
    ("credited with 100.00") is preferred over a labelled balance;
  * available credit limit is kept separate from balance;
  * investment keywords match whole words only ("observes" is not "bse").
"""
from __future__ import annotations

import re
from decimal import Decimal
from typing import Optional

from .models import ParsedTransaction, TxnType
from .text import find_date, to_decimal

I = re.I
CUR = r"(?:Rs\.?|INR|₹|Rupees)"
NUM = r"(\d[\d,]*(?:\.\d{1,2})?|\.\d{1,2})"

MONEY = re.compile(CUR + r"\s*\.?\s*" + NUM, I)
MONEY_AFTER = re.compile(NUM + r"\s*(?:Rs\.?|INR|₹|/-|rupees)", I)
CONTEXT_AMOUNT = re.compile(
    r"\b(?:debited (?:by|for|with)|credited (?:by|with)|spent|paid|amount of|txn of|transaction of|transfer of|withdrawn|sent|deducted|"
    r"payment of|refund of|reversal of|of)\s+(?:" + CUR + r"\s*)?" + NUM + r"(?!\s*%)", I)
BAL_LABEL = re.compile(
    r"(?:\b(?:avl|avbl|avail|available|clr|clear|total|updated|net|ledger|closing|remaining|new|curr(?:ent)?)?\.?\s*"
    r"(?:bal(?:ance)?|amt)|acbal|avlbal|clrbal|avlbl amt)\s*(?:is|:|-|=)?\s*$", I)
LIMIT_LABEL = re.compile(r"\b(?:avl|avbl|avail|available)\.?\s*(?:credit\s*)?(?:limit|lmt)\s*(?:is|:|-)?\s*$", I)

BALANCE = re.compile(
    r"(?:\b(?:avl|avbl|avail|available|clr|total|updated|net|ledger|closing|remaining|new)?\.?\s*bal(?:ance)?|\bacbal|\bavlbal|avlbl amt)"
    r"\s*(?:is|:|-|=)?\s*(?:(?:" + CUR + r"|USD|EUR|GBP|AED|SGD|NPR|\$)\s*)?(-?\d[\d,]*(?:\.\d{1,2})?)", I)
LIMIT = re.compile(r"\b(?:avl|avbl|avail|available)\.?\s*(?:credit\s*)?(?:limit|lmt)\s*(?:is|:|-)?\s*(?:" + CUR + r"\s*)?(\d[\d,]*(?:\.\d{1,2})?)", I)

FOOTER = re.compile(
    r"(?:\bNot (?:you|u)\b.*$|\bIf not (?:done by )?(?:you|u)\b.*$|\bTo block\b.*$|\bSMS BLOCK\b.*$|\bCall \+?\d[\d -]{6,}.*$|"
    r"\bcall-?\s*\d{7,}.*$|\bIn case\b.*$|\bCheque deposits\b.*$|https?://\S+|\b\w+\.(?:in|com)/\S*|\bT&Cs?\b.*$)", I)

DEBIT_VERBS = re.compile(
    r"\b(?:debited|debit|sent|spent|withdrawn|withdrawal|withdrew|paid|purchase[d]?|deducted|charged|transferred|dr\.?|trf to|used|"
    r"done a (?:transaction|tax/bill payment|payment)|top-up of|txn .{0,40} is successful)\b", I)
CREDIT_VERBS = re.compile(
    r"\b(?:credited|credit alert|received|deposited|refund(?:ed)?|reversed|reversal|cr\.?|added to your|has (?:a )?credit|transferred to your)\b", I)
# Used only when no explicit debit/credit verb is present ("Payment Successful! INR 149 from A/c … to SWIGGY").
WEAK_DEBIT = re.compile(r"\b(?:(?:txn|transaction) of|payment successful|(?:is|was) successful|successful(?:ly)?|executed|processed|"
                        r"made (?:on|at|using)|was used|thank you for availing|(?:card )?payment to)\b", I)
PAYEE_RECEIVED = re.compile(r"\bhas received\b.{0,40}\bfrom your\b", I)     # "<payee> has received Rs N from your A/c" = money out

VPA = re.compile(r"\b([a-zA-Z0-9][\w.\-]{1,}@[a-zA-Z][\w]{1,})\b")
REF = re.compile(
    r"(?:UPI/(?=\d{6})|\b(?:UPI\s*Ref(?:erence)?\.?\s*(?:No|Number|ID)?|UPI|Ref(?:erence)?\.?\s*(?:No|Number|ID)?|Refno|UTR(?:\s*No)?|RRN|"
    r"Txn\.?\s*(?:No|ID|Ref)|Transaction\s*(?:No|Number|ID|Ref))\.?\s*[:#\-/]?\s*)([A-Z0-9]*\d[A-Z0-9]{3,})", I)
BARE_REF = re.compile(r"(?<![\d.,])(\d{12})(?![\d.,])")
ACCOUNT = re.compile(
    r"\b(?:A/c|Acct|Account|AC|SB|CC|Card|Cards?\s+ending(?:\s+with)?|ending(?:\s+with)?)"
    r"(?:\s*(?:no|number|ending))?\.?\s*[:\-]?\s*(?:[xX*•.\-]+\s*)?(\d{2,6})\b", I)
MERCHANT = [
    re.compile(r"@UPI_([A-Z][A-Z0-9 &.\-]+?)\s+\d{2}-\d{2}-\d{4}", I),
    re.compile(r"\bon \d{1,2}-[A-Za-z]{3}-\d{2,4} (?:on|at) ([A-Za-z0-9][A-Za-z0-9 &.'\-]{1,40}?)\s*(?:\.|$)", I),
    re.compile(r"\bfor payee\s+(.+?)\s+for\s+" + CUR, I),
    re.compile(r"\bInfo:\s*(?:UPI/(?:DR|CR|P2A|P2M)?/?\d*/?)?([A-Za-z][^./]{1,40})", I),
    re.compile(r"\bUPI/(?:DR|CR|P2A|P2M|REV)?/?\d{6,}/([A-Za-z][A-Za-z0-9 &._\-]{1,40})", I),
    re.compile(r"\bUPI/([A-Za-z][A-Za-z0-9 &.\-]{1,40})/", I),                                  # "debited for UPI/SWIGGY/UPI"
    re.compile(r"\bfor\s+([A-Z][A-Z0-9 &.\-]{1,40}?)\s+(?:executed|processed)\b"),               # "AutoPay … for JIO FIBER executed"
    re.compile(r"\b(?:NEFT|IMPS|RTGS)[-/]([A-Za-z][A-Za-z0-9 &.]{2,40}?)(?=[.,]|\s+(?:on|ref|bal|avl)\b|$)", I),
    re.compile(r"\bdeposited in .{0,40}? for (?:[A-Z0-9]+-\s*)*(?:\d+\s*-\s*X*\d*\s*-\s*)?([A-Za-z][A-Za-z0-9 &.]+?(?:PRIVATE LIMITED|PVT LTD|LIMITED|LTD|LLP))", I),
    re.compile(r"\b(?:at|to|trf to|transfer to|towards|paid to|sent to|by)\s+(?:VPA\s+)?\.*([A-Za-z@][A-Za-z0-9 &.'_@\-]{1,50}?)"
               r"(?=\s+(?:on|via|using|ref|refno|upi|utr|rrn|for|dated|avl|bal|txn|thru|through|from|is|was)\b|[.,;(]|\s+\d|$)", I),
    re.compile(r"\bfrom\s+(?:VPA\s+)?([A-Za-z@][A-Za-z0-9 &.'_@\-]{1,50}?)(?=\s+(?:on|via|ref|upi|utr|credited|debited|\()|[.,;(]|$)", I),
]
NOT_MERCHANT = re.compile(r"^(?:your|you|a/?c|ac|acct|account|card|the|bank|sb|rs|inr|self|mobile|number)\b|"
                          r"^(?:upi|ref|clearing|imps|neft|rtgs|nach|ach|ecs|autopay)$|^\W*$", I)

INVESTMENT_WORDS = re.compile(
    r"\b(?:iccl|nsccl|indian clearing corporation|clearing corp(?:oration)?|groww|zerodha|upstox|kuvera|paytm money|etmoney|smallcase|angel one|"
    r"5paisa|mutual fund|sip|elss|ipo|folio|demat|nse|bse|cdsl|nsdl|sovereign gold|digital gold)\b", I)
LOAN_WORDS = re.compile(r"\b(?:loan|emi|housing finance|home loan)\b", I)


def _skip_label(text: str, start: int) -> bool:
    before = text[max(0, start - 28):start]
    return bool(BAL_LABEL.search(before) or LIMIT_LABEL.search(before))


FX = re.compile(r"(?:\b(USD|EUR|GBP|AED|SGD|AUD|CAD|JPY|CHF|THB|MYR|SAR|QAR|NPR|LKR|HKD)|(?:US)?(\$)|(€)|(£))\s*(\d[\d,]*(?:\.\d{1,2})?)(?![\d])")
_SYMBOL = {"$": "USD", "€": "EUR", "£": "GBP"}


def find_fx(text: str) -> Optional[tuple[Decimal, str, int]]:
    for m in FX.finditer(text):
        if _skip_label(text, m.start()):
            continue
        d = to_decimal(m.group(5))
        if d is not None and d > 0:
            code = m.group(1) or _SYMBOL[m.group(2) or m.group(3) or m.group(4)]
            return d, code, m.start()
    return None


def find_amount(text: str) -> tuple[Optional[Decimal], bool]:
    """Return (amount, used_contextual_fallback)."""
    for rx in (MONEY, MONEY_AFTER):
        for m in rx.finditer(text):
            if not _skip_label(text, m.start()):
                d = to_decimal(m.group(1))
                if d is not None and d > 0:
                    unit = re.match(r"\s*(lakhs?|lacs?|crores?)\b", text[m.end():], I)
                    if unit:                                   # "Rs.1.5 lakh" -> 150000
                        d *= 10_000_000 if unit.group(1).lower().startswith("crore") else 100_000
                    return d, False
    m = CONTEXT_AMOUNT.search(text)
    if m:
        d = to_decimal(m.group(1))
        if d is not None and d > 0:
            return d, True
    return None, False


def find_direction(text: str) -> Optional[TxnType]:
    if PAYEE_RECEIVED.search(text):
        return TxnType.EXPENSE
    d, c = DEBIT_VERBS.search(text), CREDIT_VERBS.search(text)
    if not d and not c and WEAK_DEBIT.search(text):
        return TxnType.EXPENSE
    if d and c and re.search(r"\b(?:has been|is|was|got) reversed\b", text, I):
        return TxnType.INCOME                  # "Rs 1,250 debited … for UPI txn to IRCTC has been reversed"
    if d and c:
        # "debited from A/c and credited to vpa" -> the first verb describes the user's side
        if re.search(r"\bcredited to your\b|\bcredited back\b|\btransferred to your\b|\brefund|\breversed|\breversal|\breceived from\b|\bdeposited in\b", text, I) and not re.search(r"\bdebited from\b", text[: c.start()], I):
            return TxnType.INCOME
        return TxnType.EXPENSE if d.start() < c.start() else TxnType.INCOME
    if d:
        return TxnType.EXPENSE
    if c:
        return TxnType.INCOME
    return None


def clean_merchant(raw: str) -> Optional[str]:
    m = re.sub(r"\s+", " ", raw).strip(" .,-_:;")
    m = re.sub(r"\s+(?:PVT\.?\s*LTD\.?|PRIVATE LIMITED|LTD\.?|LIMITED)$", "", m, flags=I)
    if not m or NOT_MERCHANT.search(m) or len(m) < 2:
        return None
    if re.fullmatch(r"[\d\s+\-]+", m):           # phone numbers / account fragments
        return None
    return m


def extract(text: str, bank_name: str, sender: str, timestamp_ms: int) -> Optional[ParsedTransaction]:
    amount, contextual = find_amount(text)
    currency = "INR"
    fx = find_fx(text)
    inr_pos = MONEY.search(text)
    if fx and (amount is None or contextual or (inr_pos and fx[2] < inr_pos.start())):
        amount, currency, contextual = fx[0], fx[1], False     # "USD 11.80 spent ... Avl Limit: INR 17,95,899.53"
    if amount is None:
        return None
    body = FOOTER.sub("", text).strip() or text
    direction = find_direction(body)
    if direction is None:
        return None

    vpa_m = VPA.search(body)
    vpa = vpa_m.group(1) if vpa_m else None
    merchant = None
    for rx in MERCHANT:
        m = rx.search(body)
        if m:
            cand = clean_merchant(m.group(1))
            if cand and "@" in cand:
                vpa = vpa or cand
                continue
            if cand:
                merchant = cand
                break

    ref = None
    m = REF.search(text)
    if m:
        ref = m.group(1)
    else:
        m = BARE_REF.search(text)
        if m and re.search(r"ref|utr|upi|rrn|txn|imps|neft", text[max(0, m.start() - 30):m.end() + 30], I):
            ref = m.group(1)

    acct = None
    for m in ACCOUNT.finditer(text):
        tail = text[m.end():m.end() + 1]
        if tail in ("/", "-") and re.match(r"[/-]\d", text[m.end():m.end() + 2]):
            continue                              # a date, not an account
        acct = m.group(1)[-4:]
        break
    if acct is None:                              # "debited from HDFC Bank XX1001"
        m = re.search(r"\b(?:bank|from|in)\s+[xX*]{2,}(\d{3,6})\b", text, I)
        acct = m.group(1)[-4:] if m else None

    bal_m = BALANCE.search(text)
    lim_m = LIMIT.search(text)
    balance = to_decimal(bal_m.group(1)) if bal_m and not (lim_m and lim_m.start() == bal_m.start()) else None
    limit = to_decimal(lim_m.group(1)) if lim_m else None

    lower = text.lower()
    is_card = bool(re.search(r"\bcredit card\b|\bblock\s?p?cc\b|\bcard ending\b|\bdebit card\b|\bcard\s+[x*]+\d{3,4}", lower))
    if is_card and re.search(r"\bcredit card (?:bill )?payment\b|\bpayment\b.*\bcredit card\b", lower) and re.search(r"\ba/c\b", lower):
        is_card = False      # a savings-account debit that pays a card bill is not a card transaction (no phantom card)
    ttype = direction
    card_credit = re.search(r"\bcredit card\b|\bblock\s?p?cc\b|\bblkcc\b", lower) or (is_card and limit is not None)
    if direction == TxnType.EXPENSE and card_credit and not re.search(r"\bpayment\b.*\bcredit card\b|\bcredit card payment\b|\btowards\b.*\bcredit card\b|\bfrom .{0,20}a/c\b", lower):
        ttype = TxnType.CREDIT
    elif direction == TxnType.EXPENSE and INVESTMENT_WORDS.search(text) and not LOAN_WORDS.search(text):
        ttype = TxnType.INVESTMENT

    channel = ("UPI" if re.search(r"\bupi\b|@", lower) else "ATM" if "atm" in lower else "NEFT" if "neft" in lower else
               "IMPS" if "imps" in lower else "CARD" if is_card else None)
    if balance is not None and balance == amount and bal_m and bal_m.start() < text.find(str(amount)):
        balance = None

    conf = 0.5 + (0.15 if acct else 0) + (0.15 if merchant or vpa else 0) + (0.1 if ref else 0) + (0.1 if balance is not None else 0)
    if contextual:
        conf -= 0.1
    return ParsedTransaction(
        amount=amount, type=ttype, bank_name=bank_name, sender=sender, sms_body=text, timestamp_ms=timestamp_ms,
        merchant=merchant, vpa=vpa, reference=ref, account_last4=acct, balance=balance, credit_limit=limit,
        is_from_card=is_card, currency=currency, channel=channel, txn_date=find_date(text), template="GENERIC", confidence=round(min(conf, 0.95), 2),
    )
