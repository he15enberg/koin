"""Score the engine against the 6,386 hand-validated SMS (skipped if the private data is absent)."""
import collections
import datetime as dt
import json
from decimal import Decimal

import pytest

from conftest import GROUND_TRUTH
from koin.engine import parse
from koin.models import Sms

pytestmark = pytest.mark.skipif(not GROUND_TRUTH.exists(), reason="private ground-truth data not present")


def _rows():
    return [json.loads(l) for l in GROUND_TRUTH.read_text(encoding="utf-8").splitlines() if l.strip()]


def _score():
    stats = collections.Counter()
    misses = collections.defaultdict(list)
    for g in _rows():
        ts = int(dt.datetime.strptime(g["sms_dt"], "%d-%m-%Y %H:%M:%S").timestamp() * 1000)
        r = parse(Sms(g["body"], g["sender"], ts))
        t = r.transaction
        gt_txn = bool(g["is_transaction"])
        stats["total"] += 1
        if gt_txn and t:
            stats["tp"] += 1
        elif gt_txn:
            stats["fn"] += 1
            misses["fn"].append(g["body"][:120])
        elif t:
            stats["fp"] += 1
            misses["fp"].append(g["body"][:120])
        if not (gt_txn and t):
            continue
        checks = {
            "amount": Decimal(g["amount"]) == t.amount,
            "type": g["type"] == t.type.value,
            "account": (g["accountLast4"] or None) == t.account_last4,
            "reference": (g["reference"] or None) == t.reference,
            "balance": (Decimal(g["balance"]) if g["balance"] else None) == t.balance,
            "vpa": (g["vpa"] or None) == t.vpa,
            "date": (g["txn_date"] or "")[:10] == (t.txn_date or "")[:10],
        }
        if g["merchant"]:
            checks["merchant"] = (t.merchant or "").lower().strip(" .") == g["merchant"].lower().strip(" .")
        for k, ok in checks.items():
            stats[k + "_n"] += 1
            stats[k + "_ok"] += ok
            if not ok and len(misses[k]) < 5:
                misses[k].append((g["template"], g.get(k if k != "account" else "accountLast4"), g["body"][:110]))
    return stats, misses


def test_engine_matches_ground_truth():
    stats, misses = _score()
    recall = stats["tp"] / (stats["tp"] + stats["fn"])
    report = {k: round(100 * stats[k + "_ok"] / stats[k + "_n"], 2) for k in
              ("amount", "type", "account", "reference", "balance", "vpa", "date", "merchant") if stats[k + "_n"]}
    print("\nrecall", round(100 * recall, 2), "fp", stats["fp"], "fn", stats["fn"], report)
    for k, v in misses.items():
        print(k, v[:5])
    assert recall >= 0.995
    assert stats["fp"] <= 5
    assert report["amount"] >= 99.9
    assert report["type"] >= 99.5
    assert report["reference"] >= 99.0
    assert report["account"] >= 99.0
