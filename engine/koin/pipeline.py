"""Batch pipeline: parse every SMS -> dedupe/link -> categorise -> summary."""
from __future__ import annotations

import collections
from dataclasses import dataclass, field
from decimal import Decimal
from typing import Iterable, Optional

from .accounts import balance_snapshots, resolve_account_banks
from .categorize import Categorizer
from .dedupe import DedupeResult, dedupe
from .engine import parse
from .models import BalanceSnapshot, BillDue, ParsedTransaction, Rejected, Sms, TxnType


@dataclass
class RunResult:
    transactions: list[ParsedTransaction]
    rejected: list[Rejected]
    duplicates: list[tuple[ParsedTransaction, str]]
    transfers: list[tuple[ParsedTransaction, ParsedTransaction]]
    parsed_sms: int = 0
    summary: dict = field(default_factory=dict)
    bills: list[BillDue] = field(default_factory=list)              # bill / due reminders (one per bill_id)
    balances: list[BalanceSnapshot] = field(default_factory=list)   # every reported balance, oldest first


def run(messages: Iterable[Sms], categorizer: Optional[Categorizer] = None, own_names: Optional[set[str]] = None) -> RunResult:
    cat = categorizer or Categorizer()
    txns, rejected, bills, bal_sms = [], [], {}, []
    n = 0
    for sms in messages:
        n += 1
        r = parse(sms)
        if r.transaction:
            txns.append(r.transaction)
        else:
            rejected.append(r.rejected)
            if r.bill:
                bills.setdefault(r.bill.bill_id, r.bill)
            if r.balance:
                bal_sms.append(r.balance)
    resolve_account_banks(txns)
    d: DedupeResult = dedupe(txns, own_names)
    for t in d.kept:
        t.category = cat.categorize(t)
    res = RunResult(d.kept, rejected, d.duplicates, d.transfers, parsed_sms=len(txns),
                    bills=sorted(bills.values(), key=lambda b: b.due_date or ""), balances=balance_snapshots(d.kept, bal_sms))
    res.summary = summarize(res, n)
    return res


def summarize(res: RunResult, total_sms: int) -> dict:
    by_month: dict = collections.defaultdict(lambda: {"income": Decimal(0), "expense": Decimal(0), "card": Decimal(0), "count": 0})
    by_cat: dict = collections.defaultdict(Decimal)
    by_credit_cat: dict = collections.defaultdict(Decimal)
    for t in res.transactions:
        month = (t.txn_date or "")[:7] or "unknown"
        m = by_month[month]
        m["count"] += 1
        if t.type == TxnType.INCOME:
            m["income"] += t.amount
            by_credit_cat[t.category] += t.amount
        elif t.type in (TxnType.EXPENSE, TxnType.INVESTMENT):
            m["expense"] += t.amount
            by_cat[t.category] += t.amount
        elif t.type == TxnType.CREDIT:
            m["card"] += t.amount
            by_cat[t.category] += t.amount
    return {
        "sms_total": total_sms,
        "sms_transactions": res.parsed_sms,
        "sms_rejected": len(res.rejected),
        "rejected_by_reason": dict(collections.Counter(r.reason for r in res.rejected).most_common()),
        "duplicates_removed": len(res.duplicates),
        "duplicates_by_reason": dict(collections.Counter(r for _, r in res.duplicates)),
        "self_transfer_pairs": len(res.transfers),
        "unique_transactions": len(res.transactions),
        "by_template": dict(collections.Counter(t.template for t in res.transactions).most_common()),
        "by_month": {k: {kk: str(vv) for kk, vv in v.items()} for k, v in sorted(by_month.items())},
        "spend_by_category": {k: str(v) for k, v in sorted(by_cat.items(), key=lambda kv: -kv[1])},
        "income_by_category": {k: str(v) for k, v in sorted(by_credit_cat.items(), key=lambda kv: -kv[1])},
    }
