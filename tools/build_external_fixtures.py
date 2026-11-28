"""Build engine/tests/data/external_real_format.json from the three MIT-licensed real-format test sets.

Run from the repo root: python tools/build_external_fixtures.py
"""
import json, os, sys
from decimal import Decimal

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import eval_ext as E  # noqa

OUT = os.path.join(HERE, "..", "engine", "tests", "data", "external_real_format.json")

SOURCES = {
    "harshsingh": ("https://github.com/harshsingh-io/indian-bank-sms-parser", "MIT", E.load_harsh),
    "kaasupilot": ("https://github.com/manojrajm/KaasuPilot", "MIT", E.load_kaasu),
    "txnparse": ("https://github.com/akshar2324/txnparse", "MIT", E.load_txnparse),
}

# Where our convention differs from the source's label.
OVERRIDES = {
    "USD 5.90 spent using ICICI Bank Card": dict(is_txn=True, direction="debit", amount="5.90", currency="USD",
        note="source ignores foreign-currency spends; Koin records them in their own currency"),
    "Recharge Successful !": dict(skip="non-bank merchant receipt (Jio); out of scope for a bank-SMS engine"),
}


def j(v):
    return str(v) if isinstance(v, Decimal) else v


cases = []
for src, (url, lic, loader) in SOURCES.items():
    for r in loader():
        c = {"source": src, "sender": r["sender"], "body": r["body"], "is_txn": r["is_txn"],
             "direction": r["direction"], "amount": j(r["amount"]), "account": r["account"], "ref": r["ref"],
             "balance": j(r["balance"]), "merchant": r["merchant"]}
        for k, ov in OVERRIDES.items():
            if r["body"].startswith(k):
                c.update(ov)
        cases.append(c)

doc = {
    "about": "Real-format Indian bank SMS test cases copied (with expected values) from three MIT-licensed projects. "
             "Account numbers and names in them are masked or invented by their authors.",
    "sources": {k: {"url": v[0], "licence": v[1]} for k, v in SOURCES.items()},
    "cases": cases,
}
os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, "w", encoding="utf-8") as f:
    json.dump(doc, f, ensure_ascii=False, indent=1)
print(len(cases), "cases ->", os.path.normpath(OUT))
