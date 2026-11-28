"""Generalisation check: run ONLY the filter + generic extractor (bank templates disabled) on the ground truth.
Approximates how the engine does on a bank/format it has no template for."""
import collections
import json
import sys
from decimal import Decimal
from pathlib import Path

import os
REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "engine"))
from koin import generic                      # noqa: E402
from koin.engine import find_bank             # noqa: E402
from koin.filters import classify_non_transaction  # noqa: E402
from koin.text import normalize               # noqa: E402

GT = Path(os.environ.get("KOIN_GROUND_TRUTH", REPO / "data" / "ground_truth" / "sms_ground_truth.jsonl"))   # private, never committed


def main():
    if not GT.exists():
        raise SystemExit(f"private ground truth not found at {GT} (set KOIN_GROUND_TRUTH)")
    rows = [json.loads(l) for l in GT.read_text(encoding="utf-8").splitlines() if l.strip()]
    st, bad = collections.Counter(), collections.defaultdict(list)
    for g in rows:
        text = normalize(g["body"])
        bank = find_bank(g["sender"])
        reason = classify_non_transaction(text)
        t = None if reason else generic.extract(text, bank.name if bank else "?", g["sender"], 0)
        gt = bool(g["is_transaction"])
        if gt and t:
            st["tp"] += 1
        elif gt:
            st["fn"] += 1
            bad["fn"].append((g["template"], reason, text[:110]))
        elif t:
            st["fp"] += 1
            bad["fp"].append((g["non_txn_reason"], text[:110]))
        if not (gt and t):
            continue
        for k, gv, tv in [("amount", Decimal(g["amount"]), t.amount), ("type", g["type"], t.type.value),
                          ("account", g["accountLast4"], t.account_last4), ("reference", g["reference"], t.reference),
                          ("balance", Decimal(g["balance"]) if g["balance"] else None, t.balance)]:
            ok = gv == tv or (k == "account" and gv and tv and (gv.endswith(tv) or tv.endswith(gv)))
            st[k + "_n"] += 1
            st[k + "_ok"] += bool(ok)
            if not ok:
                bad[k].append((g["template"], gv, tv))
        if g["merchant"] or g["vpa"]:
            gm, tm = (g["merchant"] or g["vpa"]).lower(), (t.merchant or t.vpa or "").lower()
            ok = bool(tm) and (gm in tm or tm in gm)
            st["counterparty_n"] += 1
            st["counterparty_ok"] += ok
            if not ok:
                bad["counterparty"].append((g["template"], gm[:30], tm[:30]))
    print("GENERIC-ONLY  recall %.1f%%  false-positives %d  missed %d" % (100 * st["tp"] / (st["tp"] + st["fn"]), st["fp"], st["fn"]))
    for k in ["amount", "type", "account", "reference", "balance", "counterparty"]:
        print(f"  {k:12} {100 * st[k + '_ok'] / st[k + '_n']:.1f}%  (n={st[k + '_n']})")
    for k, v in bad.items():
        print(f"\n[{k}] by template:", collections.Counter(x[0] for x in v).most_common(6))
        for x in v[:4]:
            print("   ", x)


if __name__ == "__main__":
    main()
