"""Batch dedupe and linking.

Gates, in order (the kharcha-core design, plus SMS-specific links):
  1. identical SMS (same sender core + body + timestamp)          -> drop
  2. same full reference + amount + direction                       -> duplicate
  3. IOB double-SMS: "SB-" SMS (6-digit ref prefix, has balance) and
     "payee"/"credited" SMS (full ref) for one payment              -> merge into one
  4. same content hash (amount|direction|merchant|ref) within 5 min -> duplicate
  5. card-bill payment pair: HDFC sends "PAYMENT … RECEIVED TOWARDS YOUR CREDIT CARD" on the day and
     "Payment … was credited to your card" ~1 day later, no reference. Same card + amount + date printed in
     the SMS, arrival <= 3 days apart, one "received" paired with one "credited"   -> duplicate
Self-transfers between the user's own accounts are *linked* (type TRANSFER), not dropped.
"""
from __future__ import annotations

import datetime as _dt
import hashlib
import re
from dataclasses import dataclass, field
from typing import Optional

from .models import ParsedTransaction, TxnType
from .text import IST, sender_parts

WINDOW_S = 5 * 60
PAIR_WINDOW_S = 10 * 60
CARD_PAY_WINDOW_S = 3 * 24 * 3600

_CARD_PAY = re.compile(r"\bpayment of\b.{0,40}?\b(?:(received) towards your credit card|(?:was |has been )?(credited) to your (?:credit )?card)", re.I)


def _card_payment_kind(t: ParsedTransaction) -> Optional[str]:
    """'received' | 'credited' for a credit-card bill payment acknowledgement, else None."""
    if t.type != TxnType.INCOME:
        return None
    m = _CARD_PAY.search(t.sms_body or "")
    return (m.group(1) or m.group(2)).lower() if m else None


def _ts(t: ParsedTransaction) -> float:
    if t.timestamp_ms:
        return t.timestamp_ms / 1000
    try:
        return _dt.datetime.fromisoformat(t.txn_date).replace(tzinfo=IST).timestamp() if t.txn_date else 0.0
    except ValueError:
        return 0.0


def content_hash(t: ParsedTransaction) -> str:
    """Footer-proof key: no sender, no raw body."""
    key = f"{t.amount.normalize()}|{t.type.value}|{(t.merchant or t.vpa or '').lower()}|{(t.reference or '').lower()}"
    return hashlib.sha1(key.encode()).hexdigest()[:16]


def _direction(t: ParsedTransaction) -> str:
    return "in" if t.type == TxnType.INCOME else "out"


@dataclass
class DedupeResult:
    kept: list[ParsedTransaction]
    duplicates: list[tuple[ParsedTransaction, str]] = field(default_factory=list)   # (dropped, reason)
    transfers: list[tuple[ParsedTransaction, ParsedTransaction]] = field(default_factory=list)


def dedupe(txns: list[ParsedTransaction], own_names: Optional[set[str]] = None) -> DedupeResult:
    txns = sorted(txns, key=_ts)
    out = DedupeResult(kept=[])
    seen_exact: dict = {}
    by_ref: dict = {}
    by_hash: dict = {}
    iob_full: dict = {}          # ref[:6] -> list of kept full-ref IOB txns
    card_pay: dict = {}          # (card, amount, printed date) -> [[kept txn, kind, partnered?], ...]

    def merge_into(primary: ParsedTransaction, extra: ParsedTransaction):
        for f in ("balance", "available", "account_last4", "merchant", "vpa", "channel"):
            if getattr(primary, f) in (None, "") and getattr(extra, f) not in (None, ""):
                setattr(primary, f, getattr(extra, f))

    for t in txns:
        core, _ = sender_parts(t.sender)
        exact = (core, t.sms_body, t.timestamp_ms)
        if exact in seen_exact:
            t.duplicate_of = seen_exact[exact].txn_id
            out.duplicates.append((t, "identical_sms"))
            continue
        seen_exact[exact] = t
        ts = _ts(t)

        # 3. IOB double SMS (either order)
        if t.ref_partial and t.reference:
            match = next((p for p in iob_full.get(t.reference, []) if p.amount == t.amount and _direction(p) == _direction(t)
                          and abs(_ts(p) - ts) <= PAIR_WINDOW_S), None)
            if match:
                merge_into(match, t)
                t.duplicate_of = match.txn_id
                out.duplicates.append((t, "iob_pair"))
                continue
        if t.reference and not t.ref_partial and t.bank_name == "Indian Overseas Bank":
            partner = next((p for p in out.kept if p.ref_partial and p.reference == t.reference[:6] and p.amount == t.amount
                            and _direction(p) == _direction(t) and abs(_ts(p) - ts) <= PAIR_WINDOW_S), None)
            if partner:
                out.kept.remove(partner)
                merge_into(t, partner)
                partner.duplicate_of = t.txn_id
                out.duplicates.append((partner, "iob_pair"))

        # 2. same full reference
        if t.reference and not t.ref_partial and len(t.reference) >= 8:
            k = (t.reference.lower(), t.amount, _direction(t))
            if k in by_ref:
                merge_into(by_ref[k], t)
                t.duplicate_of = by_ref[k].txn_id
                out.duplicates.append((t, "same_reference"))
                continue

        # 4. content hash in window
        h = content_hash(t)
        prev = by_hash.get(h)
        # two SMS reporting different balances after the same amount are two real transactions (two ₹60 credits, two ATM withdrawals)
        diff_balance = any(getattr(prev, f) is not None and getattr(t, f) is not None and getattr(prev, f) != getattr(t, f)
                           for f in ("balance", "available")) if prev is not None else False
        if prev is not None and abs(_ts(prev) - ts) <= WINDOW_S and prev.sms_body != t.sms_body and not diff_balance:
            t.duplicate_of = prev.txn_id
            out.duplicates.append((t, "same_content_in_window"))
            continue

        # 5. card-bill payment acknowledged twice (different wording, ~1 day apart, no reference)
        kind = _card_payment_kind(t)
        if kind:
            ck = (t.account_last4, t.amount, (t.txn_date or "")[:10])
            slot = next((s for s in card_pay.get(ck, []) if not s[2] and s[1] != kind and abs(_ts(s[0]) - ts) <= CARD_PAY_WINDOW_S), None)
            if slot:
                slot[2] = True
                merge_into(slot[0], t)
                t.duplicate_of = slot[0].txn_id
                out.duplicates.append((t, "card_payment_pair"))
                continue
            card_pay.setdefault(ck, []).append([t, kind, False])

        out.kept.append(t)
        by_hash[h] = t
        if t.reference and not t.ref_partial and len(t.reference) >= 8:
            by_ref[(t.reference.lower(), t.amount, _direction(t))] = t
            if t.bank_name == "Indian Overseas Bank":
                iob_full.setdefault(t.reference[:6], []).append(t)

    out.transfers = link_self_transfers(out.kept, own_names or set())
    return out


def link_self_transfers(txns: list[ParsedTransaction], own_names: set[str]) -> list[tuple[ParsedTransaction, ParsedTransaction]]:
    """Pair an outflow from one own account with an inflow to another own account (same amount, <=10 min, or same ref).
    Own accounts = every account_last4 seen in the data; own_names optionally confirms by payee name."""
    own_accts = {t.account_last4 for t in txns if t.account_last4 and len(t.account_last4) >= 3}
    names = {n.lower() for n in own_names}
    outs = [t for t in txns if t.type in (TxnType.EXPENSE, TxnType.TRANSFER)]
    ins = [t for t in txns if t.type == TxnType.INCOME]
    used: set[int] = set()
    pairs = []
    for o in outs:
        to_own = (o.to_account and o.to_account[-4:] in own_accts) or (o.merchant and o.merchant.lower() in names)
        for i in ins:
            if id(i) in used or i.amount != o.amount or i.account_last4 == o.account_last4:
                continue
            same_ref = o.reference and i.reference and o.reference[-12:] == i.reference[-12:]
            close = abs(_ts(i) - _ts(o)) <= PAIR_WINDOW_S
            if same_ref or (close and (to_own or (i.vpa and names and any(n.split()[0] in i.vpa.lower() for n in names)))):
                o.type = i.type = TxnType.TRANSFER
                used.add(id(i))
                pairs.append((o, i))
                break
    return pairs
