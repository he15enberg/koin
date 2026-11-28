"""Export golden fixtures for the Dart port (packages/koin_engine in the Koin app repo).

    python tools/export_golden.py [--out D:/Code/Explore/koin/packages/koin_engine/test/golden]

Inputs come from:
  * the engine's own test suite (recorded by tools/golden_recorder.py while pytest runs; the private
    ground-truth test is excluded),
  * engine/tests/data/external_real_format.json (MIT, see THIRD_PARTY_NOTICES.md),
  * public synthetic datasets: tiny-aya English (CC-BY-4.0) and FinnDot v4 English (Apache-2.0)
    (fetch with tools/download_datasets.py).
Every expected output is computed by the Python engine. Nothing is hand-written. The output is leak-scanned.
"""
import argparse
import collections
import json
import os
import re
import subprocess
import sys
from decimal import Decimal

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ENGINE = os.path.join(REPO, "engine")
TOOLS = os.path.join(REPO, "tools")
sys.path.insert(0, ENGINE)
sys.path.insert(0, TOOLS)

import pytest  # noqa: E402

import golden_recorder as rec  # noqa: E402  (patches koin.* at import; keep before the koin imports below)
from koin import accounts, bills, categorize, dedupe, engine, payee, text  # noqa: E402
from koin.models import Sms  # noqa: E402

ORIG_PARSE = rec._parse
ORIG_DEDUPE = rec._dedupe
ORIG_RESOLVE = rec._resolve
ORIG_DISPLAY = rec._display
ORIG_CATEGORIZE = rec._categorize


# ---------------------------------------------------------------- conversions (Python dict -> Dart JSON)
def minor(v):
    if v is None:
        return None
    d = Decimal(str(v)) * 100
    if d != d.to_integral_value():
        raise ValueError(f"more than 2 decimals: {v}")
    return int(d)


def dart_txn(d):
    out = {k: v for k, v in d.items() if k not in ("amount", "balance", "available", "credit_limit")}
    for k in ("amount", "balance", "available", "credit_limit"):
        out[f"{k}_minor"] = minor(d.get(k))
    out.pop("_golden_sms", None)
    return out


def dart_bill(b):
    if b is None:
        return None
    d = b.to_dict()
    d["amount_due_minor"], d["min_due_minor"] = minor(d.pop("amount_due")), minor(d.pop("min_due"))
    return d


def dart_balance(s):
    if s is None:
        return None
    d = s.to_dict()
    for k in ("balance", "available", "credit_limit"):
        d[f"{k}_minor"] = minor(d.pop(k))
    d["currency"] = "INR"
    return d


def dart_parse(r):
    return {
        "kind": "transaction" if r.transaction else "rejected",
        "transaction": dart_txn(r.transaction.to_dict()) if r.transaction else None,
        "rejection": {"reason": r.rejected.reason, "bank_name": r.rejected.bank_name} if r.rejected else None,
        "bill": dart_bill(r.bill),
        "balance": dart_balance(r.balance),
    }


def dart_rule(r):
    return {"field": r["field"], "op": r["op"], "value": r["value"], "category": r["category"],
            "direction": r.get("direction"),
            "min_amount_minor": minor(r["min_amount"]) if r.get("min_amount") is not None else None,
            "max_amount_minor": minor(r["max_amount"]) if r.get("max_amount") is not None else None}


def py_txn_from_dict(d):
    from koin.models import ParsedTransaction, TxnType
    kw = dict(d)
    kw.pop("_golden_sms", None)
    kw["type"] = TxnType(kw["type"])
    for k in ("amount", "balance", "available", "credit_limit"):
        if kw.get(k) is not None:
            kw[k] = Decimal(str(kw[k]))
    return ParsedTransaction(**kw)


# ---------------------------------------------------------------- input collection
def run_tests():
    tests = os.path.join(ENGINE, "tests")
    code = pytest.main(["-q", "-p", "no:cacheprovider", tests,
                        f"--ignore={os.path.join(tests, 'test_ground_truth.py')}"], plugins=[rec])
    if code != 0:
        sys.exit(f"engine tests failed (exit {code}); fix them before exporting")


def uniq(items, key):
    seen, out = set(), []
    for it in items:
        k = key(it)
        if k not in seen:
            seen.add(k)
            out.append(it)
    return out


def external_inputs():
    d = json.load(open(os.path.join(ENGINE, "tests", "data", "external_real_format.json"), encoding="utf-8"))
    return [{"body": c["body"], "sender": c["sender"] or "", "ts": 0} for c in d["cases"]]


def synthetic_inputs():
    import bench
    import eval_ext as E
    ty = [r for r in bench.tinyaya() if r["lang"] == "en"]
    fd = [r for r in E.load_finndot("v4") if not str(r["template"]).startswith("parser/")
          and not re.search(r"hindi|hinglish|_hi_", str(r["template"]))]
    per_template = collections.defaultdict(int)
    fd_sample = []
    for r in fd:                                  # up to 4 distinct bodies per template (formats, not volume)
        if per_template[r["template"]] < 4:
            per_template[r["template"]] += 1
            fd_sample.append(r)
    rows = [{"body": r["body"], "sender": r["sender"], "ts": 0, "src": "tiny-aya"} for r in ty]
    rows += [{"body": r["body"], "sender": r["sender"] or "", "ts": 0, "src": "finndot-v4"} for r in fd_sample]
    return rows


EXTRA_DATES = [("09/10/25", None), ("09-10-2025", "14:23:20"), ("2025-10-09", None), ("09Oct25", None), ("09-Oct-2025", "1:51 PM"),
               ("9 Oct 2025", None), ("09/OCT/2025", None), ("09.10.2025", None), ("091025", None), ("31/02/25", None), ("garbage", None)]
EXTRA_MONEY = ["1,25,000.50", "250", "5.9", ".50", "1,000.", "abc", "0", "12,34,56,789.99"]


# ---------------------------------------------------------------- export
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="D:/Code/Explore/koin/packages/koin_engine/test/golden")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)

    run_tests()
    key = lambda s: (s["body"], s["sender"], s["ts"])
    unit = uniq(rec.RECORD["sms"], key)
    ext = uniq(external_inputs(), key)
    syn = uniq(synthetic_inputs(), key)

    files = {}

    def parse_rows(inputs):
        rows = []
        for s in inputs:
            r = ORIG_PARSE(Sms(s["body"], s["sender"], s["ts"]))
            # parse() leaves category empty; the default category is exported separately (categorize.jsonl)
            rows.append({"in": {"body": s["body"], "sender": s["sender"], "ts": s["ts"]}, "out": dart_parse(r)})
        return rows

    files["parse_unit"] = parse_rows(unit)
    files["parse_external"] = parse_rows(ext)
    files["parse_synthetic"] = parse_rows(syn)
    all_parse = files["parse_unit"] + files["parse_external"] + files["parse_synthetic"]

    files["bills"] = [r for r in all_parse if r["out"]["bill"]]

    pairs = uniq(rec.RECORD["payee"] + [{"merchant": r["out"]["transaction"]["merchant"], "vpa": r["out"]["transaction"]["vpa"]}
                                        for r in all_parse if r["out"]["transaction"]], lambda p: (p["merchant"], p["vpa"]))
    files["payee"] = [{"in": p, "out": dict(zip(("payee", "payee_type"), ORIG_DISPLAY(p["merchant"], p["vpa"])))} for p in pairs]

    cat_rows = []
    default = categorize.Categorizer()
    for c in rec.RECORD["categorize"]:
        cz = categorize.Categorizer(rules=[categorize.Rule(**r) for r in c["rules"]])
        cz.learned = dict(c["learned"])
        t = py_txn_from_dict(c["txn"])
        cat_rows.append({"in": {"txn": dart_txn(c["txn"]), "rules": [dart_rule(r) for r in c["rules"]], "learned": c["learned"]},
                         "out": ORIG_CATEGORIZE(cz, t)})
    for r in all_parse:
        if r["out"]["transaction"]:
            t = ORIG_PARSE(Sms(r["in"]["body"], r["in"]["sender"], r["in"]["ts"])).transaction
            cat_rows.append({"in": {"txn": dart_txn(t.to_dict()), "rules": [], "learned": {}}, "out": ORIG_CATEGORIZE(default, t)})
    files["categorize"] = uniq(cat_rows, lambda x: json.dumps(x["in"], sort_keys=True))

    rows = []
    for sc in uniq(rec.RECORD["dedupe"] + rec.RECORD["resolve"], lambda s: json.dumps(s, sort_keys=True)):
        txns = [ORIG_PARSE(Sms(s["body"], s["sender"], s["ts"])).transaction for s in sc["sms"]]
        txns = [t for t in txns if t is not None]
        ORIG_RESOLVE(txns)
        d = ORIG_DEDUPE(txns, set(sc["own_names"]))
        rows.append({"in": {"sms": sc["sms"], "own_names": sc["own_names"]},
                     "out": {"kept": [dart_txn(t.to_dict()) for t in d.kept],
                             "duplicates": [{"txn_id": t.txn_id, "reason": why, "duplicate_of": t.duplicate_of} for t, why in d.duplicates],
                             "self_transfers": [[o.txn_id, i.txn_id] for o, i in d.transfers],
                             "balances": [dart_balance(s) for s in accounts.balance_snapshots(d.kept)]}})
    files["reconcile"] = rows

    tx = []
    for s in unit + ext + syn:
        n = text.normalize(s["body"])
        tx.append({"fn": "normalize", "in": s["body"], "out": n})
        tx.append({"fn": "find_date", "in": n, "out": text.find_date(n)})
    for snd in sorted({s["sender"] for s in unit + ext + syn}):
        tx.append({"fn": "sender_parts", "in": snd, "out": list(text.sender_parts(snd))})
        tx.append({"fn": "is_personal_number", "in": snd, "out": text.is_personal_number(snd)})
    amounts = set(EXTRA_MONEY)
    for s in unit + ext:
        amounts.update(re.findall(r"\d[\d,]*(?:\.\d{1,2})?", s["body"]))
    for raw in sorted(amounts):
        dec = text.to_decimal(raw)
        try:
            out = minor(dec) if dec is not None else None
        except ValueError:
            continue
        tx.append({"fn": "money", "in": raw, "out": out})
    for d, t in EXTRA_DATES:
        tx.append({"fn": "iso_date", "in": [d, t], "out": text.iso_date(d, t)})
    files["text"] = uniq(tx, lambda x: json.dumps(x, sort_keys=True))

    for name, rows in files.items():
        with open(os.path.join(a.out, f"{name}.jsonl"), "w", encoding="utf-8", newline="\n") as f:
            for r in rows:
                f.write(json.dumps(r, sort_keys=True, ensure_ascii=False) + "\n")

    counts = {k: len(v) for k, v in files.items()}
    src = collections.Counter(s.get("src") for s in syn)
    notice = f"""# Golden fixtures: sources and licences

Generated by `tools/export_golden.py` in the Koin parser-engine repo. **Do not edit by hand.** Every expected
output was computed by the Python reference engine. Re-export whenever the Python engine changes.

| File | Rows | Inputs from |
|---|---|---|
""" + "\n".join(f"| `{k}.jsonl` | {v} | " + {
        "parse_unit": "SMS used by the engine's own test suite (synthetic, written for the tests)",
        "parse_external": "real-format test SMS from MIT projects: harshsingh-io/indian-bank-sms-parser, manojrajm/KaasuPilot, akshar2324/txnparse",
        "parse_synthetic": f"tiny-aya-sms-extract English ({src['tiny-aya']} rows, CC-BY-4.0, Anshul-Amin / Meowniece) and FinnDot finnai-slm-data-v4 English ({src['finndot-v4']} rows, Apache-2.0, finndot); fully synthetic",
        "bills": "subset of the parse files that produced a bill",
        "payee": "(merchant, vpa) pairs from the tests and all parse files",
        "categorize": "categoriser calls from the tests + the default category of every parsed transaction",
        "reconcile": "dedupe / account-bank scenarios from the engine's tests",
        "text": "normalisation, dates, sender ids and money parsing over all inputs",
    }[k] + " |" for k, v in counts.items()) + """

No real personal SMS are included. The export is checked with `tools/leak_scan.py` against the private data.
Attribution: tiny-aya data is CC-BY-4.0 (https://huggingface.co/datasets/Meowniece/tiny-aya-sms-extract-v2-data);
FinnDot data is Apache-2.0 (https://huggingface.co/datasets/finndot/finnai-slm-data-v4); MIT notices are in the
app repo's packages/koin_engine/THIRD_PARTY_NOTICES.md.
"""
    open(os.path.join(a.out, "NOTICE.md"), "w", encoding="utf-8", newline="\n").write(notice)
    print(json.dumps(counts))

    scan = subprocess.run([sys.executable, os.path.join(TOOLS, "leak_scan.py"), a.out], capture_output=True, text=True)
    print(scan.stdout.strip().splitlines()[-1] if scan.stdout.strip() else scan.stderr)
    if scan.returncode != 0:
        sys.exit("LEAK SCAN FAILED: " + scan.stdout)


if __name__ == "__main__":
    main()
