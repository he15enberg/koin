"""Headline benchmark for koin on external datasets (our conventions applied).

  * tiny-aya: status=failed -> not a transaction (koin rejects failed payments); reversed -> a credit transaction.
  * FinnDot v4: deduplicated, PennyWise-derived 'parser/' rows dropped, foreign (non-INR) banks reported separately.
Usage: python tools/bench.py [--fails N]   (datasets: python tools/download_datasets.py)
"""
import collections, json, glob, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import eval_ext as E  # noqa

INDIAN10 = {"SBI", "HDFC", "AXIS", "ICICI", "KOTAK", "UNION", "BOB", "IDFC", "PAYTM", "PNB"}
INDIAN_OTHER = {"FederalBank", "ICICIBank", "AxisBank", "YES", "INDUS", "IndusIndBank", "YesBank", "HDFCBank", "KotakBank",
                "BandhanBank", "CanaraBank", "IDFCFirstBank", "BankOfBaroda", "SouthIndianBank", "PROMO", "Slice", "Epfo"}


def tinyaya():
    rows = []
    for f in sorted(glob.glob(E.ROOT + "hf_tinyaya/data/*.jsonl")):
        for line in open(f, encoding="utf-8"):
            r = json.loads(line)
            g = r["gold"]
            is_txn = g["is_transaction"] and g.get("status") != "failed"
            d = g.get("type") if is_txn else None
            if g.get("status") == "reversed":
                d = "credit"
            rows.append(E.rec("tinyaya", r["sms"], "", is_txn, d, g.get("amount") if is_txn else None,
                              g.get("account_last4") if is_txn else None, g.get("reference") if is_txn else None,
                              g.get("balance") if is_txn else None, g.get("counterparty") if is_txn else None, lang=r["lang"]))
    return rows


def line(name, rows):
    s, fails = E.score(rows)
    p = lambda a, b: f"{100*a/b:5.1f}%" if b else "  n/a"
    print(f"{name:26s} n={len(rows):5d} recall {p(s['pos']-s['miss'], s['pos'])}  FP {p(s['fp'], s['neg'])}  amt {p(s['amt_ok'], s['amt_n'])}"
          f"  dir {p(s['dir_ok'], s['dir_n'])}  acct {p(s['acct_ok'], s['acct_n'])}  ref {p(s['ref_ok'], s['ref_n'])}"
          f"  bal {p(s['bal_ok'], s['bal_n'])}  merch {p(s['mer_ok'], s['mer_n'])}")
    return fails


def main():
    nfail = int(sys.argv[sys.argv.index("--fails") + 1]) if "--fails" in sys.argv else 0
    ext = E.load_harsh() + E.load_kaasu() + E.load_txnparse()
    ty = tinyaya()
    fd = [r for r in E.load_finndot("v4") if not str(r["template"]).startswith("parser/")]
    # English only: Hindi/Hinglish are out of scope. Their non-transactions are still checked for false positives.
    non_en = lambda r: bool(re.search(r"hindi|hinglish|_hi_", str(r.get("template")))) or r.get("lang") in ("hi", "hinglish")
    fd_en = [r for r in fd if not non_en(r)]
    sets = [("external real-format", ext), ("tiny-aya en", [r for r in ty if r["lang"] == "en"])]
    sets.append(("finndot v4 India top-10", [r for r in fd_en if r["bank"] in INDIAN10]))
    sets.append(("finndot v4 India other", [r for r in fd_en if r["bank"] in INDIAN_OTHER]))
    sets.append(("finndot v4 foreign", [r for r in fd_en if r["bank"] not in INDIAN10 | INDIAN_OTHER]))
    sets.append(("non-English negatives", [r for r in ty + fd if non_en(r) and not r["is_txn"]]))
    for name, rows in sets:
        fails = line(name, rows)
        if nfail:
            for k, v in fails.items():
                seen = set()
                for r, got in v:
                    key = re.sub(r"\d", "9", r["body"])[:60]
                    if key in seen:
                        continue
                    seen.add(key)
                    print(f"   [{k}] got={got!r} gold={r['direction']},{r['amount']},{r['account']},{r['merchant']!r} | {r['body'][:150]!r}")
                    if len(seen) >= nfail:
                        break


if __name__ == "__main__":
    main()
