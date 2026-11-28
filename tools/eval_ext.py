"""Load the external SMS datasets into one schema, check their label quality, and score koin on them."""
import collections, glob, json, re, sys
from decimal import Decimal, InvalidOperation

import os as _os
_REPO = _os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))
ROOT = _os.environ.get("KOIN_DATASETS", _os.path.join(_REPO, "external", "datasets")).replace("\\", "/").rstrip("/") + "/"   # see tools/download_datasets.py
sys.path.insert(0, _os.path.join(_REPO, "engine"))
from koin import parse, Sms, TxnType  # noqa

FOREIGN = {"ADCB", "FAB", "ENBD", "CIB", "NBE", "MASHREQ", "ALRAJHI", "SNB", "QNB", "HSBC_UAE", "EMIRATESNBD", "LIV",
           "ALINMA", "MEEZAN", "PluxeeBank"}


def D(x):
    if x is None or x == "":
        return None
    try:
        return Decimal(str(x).replace(",", ""))
    except InvalidOperation:
        return None


def rec(src, body, sender, is_txn, direction=None, amount=None, account=None, ref=None, balance=None, merchant=None, **extra):
    return dict(src=src, body=body or "", sender=sender or "", is_txn=is_txn, direction=direction, amount=D(amount),
                account=str(account) if account not in (None, "") else None, ref=ref, balance=D(balance),
                merchant=merchant, **extra)


def load_finndot(tag):
    out, seen = [], {}
    for f in sorted(glob.glob(ROOT + f"hf_finndot_{tag}/*.jsonl")):
        for line in open(f, encoding="utf-8"):
            r = json.loads(line)
            if r.get("task") != "sms" or not r.get("sms"):
                continue
            g = r.get("gold") or {}
            t = g.get("type")
            direction = {"EXPENSE": "debit", "CREDIT": "debit", "INVESTMENT": "debit", "INCOME": "credit"}.get(t)
            x = rec(f"finndot_{tag}", r["sms"], r.get("sender"), bool(g), direction, g.get("amount"), g.get("account"),
                    None, g.get("balance"), g.get("merchant"), gold_type=t, bank=r.get("bank"),
                    template=r.get("template_id"), split=f.rsplit("/", 1)[-1])
            key = (r["sms"], r.get("sender"))
            if key in seen:
                seen[key]["_dups"] += 1
                if json.dumps(g, sort_keys=True) != seen[key]["_gold"]:
                    seen[key]["_conflict"] = True
                continue
            x["_dups"], x["_gold"], x["_conflict"] = 0, json.dumps(g, sort_keys=True), False
            seen[key] = x
            out.append(x)
    return out


def load_tinyaya():
    out = []
    for f in sorted(glob.glob(ROOT + "hf_tinyaya/data/*.jsonl")):
        for line in open(f, encoding="utf-8"):
            r = json.loads(line)
            g = r["gold"]
            out.append(rec("tinyaya", r["sms"], "", g["is_transaction"], g.get("type"), g.get("amount"),
                           g.get("account_last4"), g.get("reference"), g.get("balance"), g.get("counterparty"),
                           lang=r.get("lang"), split=f.rsplit("/", 1)[-1], family=r.get("family")))
    return out


def load_kaasu():
    src = open(ROOT + "manojrajm_KaasuPilot/scripts/test-sms-parser.mts", encoding="utf-8").read()
    out = []
    for m in re.finditer(r"\{ name: '((?:[^'\\]|\\.)*)', sender: '([^']*)',\s*body: '((?:[^'\\]|\\.)*)',\s*expect: (\{.*?\}|'reject') \}", src, re.S):
        name, sender, body, exp = m.groups()
        body = body.encode().decode("unicode_escape").encode("latin-1").decode("utf-8")
        if exp == "'reject'":
            out.append(rec("kaasupilot", body, sender, False, name=name)); continue
        e = dict(re.findall(r"(\w+): ('[^']*'|\d+)", exp))
        e = {k: v.strip("'") for k, v in e.items()}
        p = lambda k: (Decimal(e[k]) / 100) if k in e else None
        out.append(rec("kaasupilot", body, sender, True, e.get("direction"), p("amountPaise"), e.get("accountLastFour"),
                       e.get("referenceNo"), p("balancePaise"), e.get("merchant"), name=name))
    return out


def load_txnparse():
    out = []
    for f in sorted(glob.glob(ROOT + "akshar2324_txnparse/src/main/resources/txnparse/rules/*.json")):
        d = json.load(open(f, encoding="utf-8"))
        for s in d.get("samples", []):
            e = s.get("expected")
            if not e:
                out.append(rec("txnparse", s["sms"], s.get("sender"), False)); continue
            out.append(rec("txnparse", s["sms"], s.get("sender"), True, (e.get("type") or "").lower() or None,
                           e.get("amount"), e.get("account"), e.get("ref"), e.get("balance"), e.get("merchant"),
                           real_source=s.get("source")))
    return out


def load_harsh():
    out = []
    for f in sorted(glob.glob(ROOT + "harshsingh-io_indian-bank-sms-parser/tests/fixtures/*/*.json")):
        d = json.load(open(f, encoding="utf-8"))
        e = d["expect"]
        prof = f.replace("\\", "/").split("/")[-2]
        if e.get("status") != "parsed":
            out.append(rec("harshsingh", d["text"], d.get("sender"), False, profile=prof, why=e.get("ignore_reason") or e.get("status"))); continue
        amt = Decimal(e["amount_paise"]) / 100 if "amount_paise" in e else None
        bal = Decimal(e["balance_paise"]) / 100 if e.get("balance_paise") is not None else None
        out.append(rec("harshsingh", d["text"], d.get("sender"), True, e.get("direction"), amt, e.get("account"),
                       e.get("ref"), bal, e.get("payee"), profile=prof))
    return out


# ---------- label-quality checks ----------
def digits(s):
    return re.sub(r"[^\d]", "", s or "")


def amount_in_text(a, body):
    if a is None:
        return True
    b = body.replace(",", "")
    q = a.normalize()
    cands = {f"{a:.2f}", f"{q:f}", str(int(a)) if a == int(a) else f"{q:f}"}
    return any(c in b for c in cands) or str(int(a)) in digits(body)


def quality(rows):
    q = collections.Counter()
    for r in rows:
        q["rows"] += 1
        q["txn" if r["is_txn"] else "non_txn"] += 1
        if not r["is_txn"]:
            continue
        if r["amount"] is None:
            q["txn_no_amount"] += 1
        elif not amount_in_text(r["amount"], r["body"]):
            q["amount_not_in_text"] += 1
        if r["account"] and r["account"][-3:] not in r["body"]:
            q["account_not_in_text"] += 1
        if r["ref"] and str(r["ref"]) not in r["body"]:
            q["ref_not_in_text"] += 1
        if r["balance"] is not None and not amount_in_text(r["balance"], r["body"]):
            q["balance_not_in_text"] += 1
        if r["merchant"] and r["merchant"].lower().split()[0] not in r["body"].lower():
            q["merchant_not_in_text"] += 1
    return q


# ---------- score koin ----------
def score(rows):
    s = collections.Counter()
    fails = collections.defaultdict(list)
    for r in rows:
        res = parse(Sms(r["body"], r["sender"], 0))
        t = res.transaction
        if not r["is_txn"]:
            s["neg"] += 1
            if t:
                s["fp"] += 1; fails["false_positive"].append((r, f"{t.type} {t.amount}"))
            continue
        s["pos"] += 1
        if not t:
            s["miss"] += 1; fails["missed"].append((r, res.rejected.reason if res.rejected else "?")); continue
        if r["amount"] is not None:
            s["amt_n"] += 1
            if t.amount == r["amount"]:
                s["amt_ok"] += 1
            else:
                fails["amount"].append((r, str(t.amount)))
        if r["direction"] in ("debit", "credit"):
            s["dir_n"] += 1
            ours = "credit" if t.type == TxnType.INCOME else ("debit" if t.type in (TxnType.EXPENSE, TxnType.CREDIT, TxnType.INVESTMENT) else "other")
            if ours == r["direction"]:
                s["dir_ok"] += 1
            else:
                fails["direction"].append((r, str(t.type)))
        if r["account"]:
            s["acct_n"] += 1
            if t.account_last4 and (r["account"].endswith(t.account_last4) or t.account_last4.endswith(r["account"][-4:])):
                s["acct_ok"] += 1
            else:
                fails["account"].append((r, t.account_last4))
        if r["ref"]:
            s["ref_n"] += 1
            if t.reference and (str(r["ref"]) in t.reference or t.reference in str(r["ref"])):
                s["ref_ok"] += 1
            else:
                fails["ref"].append((r, t.reference))
        if r["balance"] is not None:
            s["bal_n"] += 1
            if t.balance == r["balance"] or t.available == r["balance"]:
                s["bal_ok"] += 1
            else:
                fails["balance"].append((r, str(t.balance or t.available)))
        if r["merchant"]:
            s["mer_n"] += 1
            ours = (t.merchant or t.vpa or "").lower()
            gm = r["merchant"].lower()
            if ours and (gm in ours or ours in gm or gm.split()[0] in ours):
                s["mer_ok"] += 1
            else:
                fails["merchant"].append((r, t.merchant or t.vpa))
    return s, fails


def pct(a, b):
    return f"{100*a/b:.1f}% ({a}/{b})" if b else "n/a"


def summarize(name, rows, by=None):
    q = quality(rows)
    s, fails = score(rows)
    print(f"\n#### {name}")
    print("quality:", dict(q))
    print(f"recall {pct(s['pos']-s['miss'], s['pos'])} | FP {pct(s['fp'], s['neg'])} | amount {pct(s['amt_ok'], s['amt_n'])} | "
          f"direction {pct(s['dir_ok'], s['dir_n'])} | account {pct(s['acct_ok'], s['acct_n'])} | ref {pct(s['ref_ok'], s['ref_n'])} | "
          f"balance {pct(s['bal_ok'], s['bal_n'])} | merchant {pct(s['mer_ok'], s['mer_n'])}")
    for k, v in fails.items():
        print(f"  [{k}] {len(v)}")
        for r, got in v[:4]:
            print(f"     got={got!r} gold={r['direction']},{r['amount']},{r['account']},{r['merchant']!r} | {r['sender']} | {r['body'][:170]!r}")
    if by:
        groups = collections.defaultdict(list)
        for r in rows:
            groups[r.get(by)].append(r)
        print(f"  by {by}:")
        for g, rs in sorted(groups.items(), key=lambda kv: -len(kv[1])):
            ss, _ = score(rs)
            print(f"    {str(g):28s} n={len(rs):5d} recall {pct(ss['pos']-ss['miss'], ss['pos'])} FP {pct(ss['fp'], ss['neg'])} amt {pct(ss['amt_ok'], ss['amt_n'])} dir {pct(ss['dir_ok'], ss['dir_n'])}")
    return s


if __name__ == "__main__":
    which = sys.argv[1:] or ["kaasupilot", "txnparse", "harshsingh", "tinyaya", "finndot_v4", "finndot_v1"]
    for w in which:
        if w.startswith("finndot"):
            rows = load_finndot(w.split("_")[1])
            dup = sum(r["_dups"] for r in rows); conf = sum(r["_conflict"] for r in rows)
            tmpl = collections.Counter(r["template"] for r in rows)
            banks = collections.Counter(r["bank"] for r in rows)
            pw = sum(1 for r in rows if str(r["template"]).startswith("parser/"))
            print(f"\n==== {w}: unique sms {len(rows)}, duplicate copies {dup}, conflicting labels {conf}, templates {len(tmpl)}, banks {len(banks)}, from parser tests {pw}")
            print("  banks:", banks.most_common(50))
            print("  gold types:", collections.Counter(r["gold_type"] for r in rows))
            summarize(w, rows, by="bank")
        else:
            rows = {"kaasupilot": load_kaasu, "txnparse": load_txnparse, "harshsingh": load_harsh, "tinyaya": load_tinyaya}[w]()
            print(f"\n==== {w}: {len(rows)} rows")
            summarize(w, rows, by={"tinyaya": "lang", "harshsingh": "profile"}.get(w))
