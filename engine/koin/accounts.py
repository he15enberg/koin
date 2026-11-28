"""Batch helpers about accounts: which bank an account belongs to, and balance snapshots.

Bank UPI apps report UPI payments for *linked accounts of other banks* (SBI's UPI app sends "Dear SBI UPI User,
ur A/cX1234 debited…" for an HDFC account). Taken at face value that creates a phantom "SBI 1234" next to
"HDFC 1234" (axio shows exactly this). resolve_account_banks() fixes it: if the last-4 is only ever seen from
another bank's own senders, the transaction is moved to that bank and the UPI app is kept in `reported_bank`.
"""
from __future__ import annotations

import collections

from .models import BalanceSnapshot, ParsedTransaction
from .text import ms_to_iso, sender_parts

UPI_APP_SENDERS = {"SBIUPI"}        # sender cores that report linked accounts of any bank


def resolve_account_banks(txns: list[ParsedTransaction]) -> int:
    """Re-attribute UPI-app SMS to the account's real bank. Returns how many were changed."""
    own: dict[str, set[str]] = collections.defaultdict(set)
    for t in txns:
        if t.account_last4 and sender_parts(t.sender)[0] not in UPI_APP_SENDERS:
            own[t.account_last4].add(t.bank_name)
    changed = 0
    for t in txns:
        if not t.account_last4 or sender_parts(t.sender)[0] not in UPI_APP_SENDERS:
            continue
        banks = own.get(t.account_last4, set())
        if len(banks) == 1 and t.bank_name not in banks:
            t.reported_bank, t.bank_name = t.bank_name, next(iter(banks))
            changed += 1
    return changed


def balance_snapshots(txns: list[ParsedTransaction], extra: list[BalanceSnapshot] = ()) -> list[BalanceSnapshot]:
    """Every balance an SMS reported, oldest first. The app keeps the latest per (bank, account)."""
    snaps = [BalanceSnapshot(bank_name=t.bank_name, account_last4=t.account_last4,
                             as_of=ms_to_iso(t.timestamp_ms) or t.txn_date, balance=t.balance, available=t.available,
                             credit_limit=t.credit_limit, source="transaction", sms_id=t.sms_id, txn_id=t.txn_id)
             for t in txns if t.balance is not None or t.available is not None or t.credit_limit is not None]
    snaps += list(extra)
    return sorted(snaps, key=lambda s: s.as_of or "")


def latest_balances(snaps: list[BalanceSnapshot]) -> dict[tuple[str, str], BalanceSnapshot]:
    out: dict = {}
    for s in snaps:
        out[(s.bank_name, s.account_last4 or "")] = s
    return out
