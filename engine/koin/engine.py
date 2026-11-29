"""Single-SMS pipeline:  sender dispatch -> bank templates -> non-txn filter -> generic extractor."""
from __future__ import annotations

import hashlib
import re
from typing import Optional

from . import generic
from .banks import ADVISORY_SENDERS, NON_BANK_SENDERS, REGISTRY, Bank, Template
from .bills import parse_bill
from .filters import classify_non_transaction, strip_promo_tail
from .models import BalanceSnapshot, ParsedTransaction, ParseResult, Rejected, Sms, TxnType
from .payee import display_payee
from .text import MAX_BODY, find_date, iso_date, is_personal_number, ms_to_iso, normalize, sender_parts, to_decimal

_UNGLUE = re.compile(r"(?<=\d)(?=(?:debited|credited|received|withdrawn|spent|sent|will|is|was|has|from|to|on|at|by|via)\b)", re.I)
_LOOSE_BAL = re.compile(r"\bbal(?:ance)?\b.{0,40}?\b(?:is|:)\s*(?:Rs\.?|INR|₹)\s*\.?\s*" + generic.NUM, re.I)
_MONEYISH = re.compile(r"(?:Rs\.?|INR|₹)\s*\.?\s*\d|\d\s*(?:Rs|INR)\b", re.I)


def find_bank(sender: str) -> Optional[Bank]:
    core, _ = sender_parts(sender)
    if NON_BANK_SENDERS.match(core):
        return None
    for bank in REGISTRY:
        if bank.can_handle(core):
            return bank
    return None


def _from_template(t: Template, bank: Bank, m: re.Match, sms: Sms, text: str) -> ParsedTransaction:
    g = {k: v for k, v in m.groupdict().items() if v is not None}
    g.setdefault("channel", t.channel)
    g["type"] = t.type
    if t.post:
        g = t.post(g)
    cp, vpa = g.get("cp"), g.get("vpa")
    if cp and "@" in cp and not vpa:
        vpa, cp = cp, None
    cp = re.sub(r"\s+", " ", cp).strip(" ._") if cp else None
    txn_date = iso_date(g.get("date"), g.get("time"))
    return ParsedTransaction(
        amount=to_decimal(g["amt"]), type=g["type"], bank_name=bank.name, sender=sms.sender, sms_body=sms.body,
        timestamp_ms=sms.timestamp_ms, merchant=cp or None, vpa=vpa, reference=g.get("ref"),
        ref_partial=bool(g.get("ref_partial")), account_last4=(g.get("acct") or "")[-4:] or None, to_account=g.get("to"),
        balance=to_decimal(g.get("bal")), available=to_decimal(g.get("avl")), credit_limit=to_decimal(g.get("lim")),
        is_from_card=t.is_card, channel=g.get("channel"), txn_date=txn_date or ms_to_iso(sms.timestamp_ms),
        date_source="body" if txn_date else "sms_timestamp", template=t.id, confidence=1.0, sms_id=sms.sms_id,
    )


def _sanity_check_date(t: ParsedTransaction, ts_ms: int) -> ParsedTransaction:
    """Banks occasionally print a wrong date (HDFC sent '28/12/26' for 28-Dec-2025). If the body date is more
    than 7 days away from when the SMS arrived, trust the SMS timestamp and flag it."""
    if not ts_ms or not t.txn_date or t.date_source != "body":
        return t
    import datetime as _dt
    try:
        body_day = _dt.date.fromisoformat(t.txn_date[:10])
    except ValueError:
        return t
    from .text import ist_from_ms
    recv = ist_from_ms(ts_ms)
    if abs((body_day - recv.date()).days) > 7:
        t.txn_date, t.date_source = recv.isoformat(timespec="seconds"), "sms_timestamp_body_date_implausible"
    return t


def sms_key(sms: Sms) -> str:
    """Stable id for an SMS: the same message re-scanned from the inbox always gets the same id."""
    core, _ = sender_parts(sms.sender)
    return hashlib.sha1(f"{core}|{normalize(sms.body or '')}|{sms.timestamp_ms or 0}".encode()).hexdigest()[:16]


def _balance_snapshot(text: str, bank: Optional[Bank], core: str, sms: Sms) -> Optional[BalanceSnapshot]:
    bal_m, lim_m = generic.BALANCE.search(text), generic.LIMIT.search(text)
    if not bal_m:   # "available balance in your A/c XX1234 is Rs.9,000.00"
        bal_m = _LOOSE_BAL.search(text)
    if not bal_m and not lim_m:
        return None
    acct = None
    for m in generic.ACCOUNT.finditer(text):
        acct = m.group(1)[-4:]
        break
    return BalanceSnapshot(bank_name=bank.name if bank else core, account_last4=acct,
                           as_of=ms_to_iso(sms.timestamp_ms) or find_date(text),
                           balance=to_decimal(bal_m.group(1)) if bal_m and not (lim_m and lim_m.start() == bal_m.start()) else None,
                           credit_limit=to_decimal(lim_m.group(1)) if lim_m else None, source="balance_sms", sms_id=sms.sms_id)


def parse(sms: Sms) -> ParseResult:
    r = _parse(sms)
    t = r.transaction
    if t:
        _sanity_check_date(t, sms.timestamp_ms)
        t.txn_id = sms_key(sms)
        t.payee, t.payee_type = display_payee(t.merchant, t.vpa)
    elif r.rejected and r.rejected.reason in ("reminder_due", "balance_info"):
        text = normalize(sms.body or "")
        bank = find_bank(sms.sender)
        core, _ = sender_parts(sms.sender)
        if r.rejected.reason == "reminder_due":
            r.bill = parse_bill(text, bank.name if bank else None, sms.sender, sms.timestamp_ms, sms.body, sms.sms_id)
        else:
            r.balance = _balance_snapshot(text, bank, core, sms)
    return r


def _parse(sms: Sms) -> ParseResult:
    body = sms.body or ""
    if len(body) > MAX_BODY or not body.strip():
        return ParseResult(rejected=Rejected("empty_or_oversized", sms.sender, body, sms.sms_id))
    text = normalize(body)
    core, suffix = sender_parts(sms.sender)
    bank = find_bank(sms.sender)

    # 1. exact bank templates
    if bank:
        for t in bank.templates:
            m = t.regex.fullmatch(text)
            if m:
                return ParseResult(transaction=_from_template(t, bank, m, sms, text))

    def reject(reason: str) -> ParseResult:
        return ParseResult(rejected=Rejected(reason, sms.sender, body, sms.sms_id, bank.name if bank else None))

    # 2. sender-level gates
    if any(code in core for code in ADVISORY_SENDERS):
        return reject("advisory")
    if NON_BANK_SENDERS.match(core):
        return reject("non_bank_sender")
    if is_personal_number(sms.sender):
        return reject("personal_sender")
    if suffix in ("P", "G"):
        return reject("promotional_sender" if suffix == "P" else "government_sender")

    # 3. content filter (a trailing marketing sentence on a real alert is ignored)
    text = _UNGLUE.sub(" ", text)          # "Rs 1,61,300received" / "A/c x5768is debited" -> spaced
    text = strip_promo_tail(text)
    reason = classify_non_transaction(text)
    if reason:
        return reject(reason)

    # 4. generic extractor (known bank, or any money-looking SMS from an alphanumeric sender)
    if not (_MONEYISH.search(text) or generic.MONEY.search(text) or generic.MONEY_AFTER.search(text) or generic.find_fx(text)) \
            and not re.search(r"\b(?:debited|credited)\b", text, re.I):
        return reject("no_amount")
    txn = generic.extract(text, bank.name if bank else core, sms.sender, sms.timestamp_ms)
    if txn is None:
        return reject("unrecognized")
    txn.sms_body = body
    txn.sms_id = sms.sms_id
    if not bank:
        txn.confidence = round(txn.confidence - 0.2, 2)   # unknown sender: suggestion only
    if not txn.txn_date:
        txn.txn_date, txn.date_source = ms_to_iso(sms.timestamp_ms), "sms_timestamp"
    return ParseResult(transaction=txn)
