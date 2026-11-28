"""Out-of-sample: real-format SMS from three MIT-licensed projects (see tests/data/external_real_format.json)."""
import json
import os
from decimal import Decimal

import pytest

from koin import Sms, TxnType, parse

DATA = json.load(open(os.path.join(os.path.dirname(__file__), "data", "external_real_format.json"), encoding="utf-8"))
CASES = [c for c in DATA["cases"] if not c.get("skip")]


def _direction(t):
    if t.type == TxnType.INCOME:
        return "credit"
    if t.type in (TxnType.EXPENSE, TxnType.CREDIT, TxnType.INVESTMENT):
        return "debit"
    return "other"


@pytest.mark.parametrize("c", CASES, ids=[f"{c['source']}:{c['body'][:40]}" for c in CASES])
def test_external_case(c):
    r = parse(Sms(c["body"], c["sender"], 0))
    t = r.transaction
    if not c["is_txn"]:
        assert t is None, f"false positive: {t.type} {t.amount}"
        return
    assert t is not None, f"missed: {r.rejected.reason if r.rejected else '?'}"
    if c["amount"] is not None:
        assert t.amount == Decimal(c["amount"])
    if c.get("currency"):
        assert t.currency == c["currency"]
    if c["direction"] in ("debit", "credit"):
        assert _direction(t) == c["direction"]
    if c["account"]:
        assert t.account_last4 and c["account"].endswith(t.account_last4[-3:])
    if c["ref"]:
        assert t.reference and (c["ref"] in t.reference or t.reference in c["ref"])
    if c["balance"] is not None:
        assert Decimal(c["balance"]) in (t.balance, t.available, t.credit_limit)


def _merchant_ok(c, t):
    g = c["merchant"].lower()
    ours = (t.merchant or t.vpa or "").lower()
    return bool(ours) and (g in ours or ours in g or g.split()[0] in ours)


def test_external_merchant_ratchet():
    """Merchant naming is fuzzy across projects, so it is a ratchet, not a per-case assert. Raise the floor as it improves."""
    n = ok = 0
    for c in CASES:
        if not c["is_txn"] or not c["merchant"]:
            continue
        t = parse(Sms(c["body"], c["sender"], 0)).transaction
        n += 1
        ok += bool(t and _merchant_ok(c, t))
    assert ok / n >= 0.65, f"merchant {ok}/{n}"
