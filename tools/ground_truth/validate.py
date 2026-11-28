import json, re, collections, sys
from decimal import Decimal as D
out = json.load(open(sys.argv[1], encoding="utf-8"))
tx = [o for o in out if o["is_transaction"]]
print("transactions:", len(tx), " non-txn:", sum(o["is_transaction"] is False for o in out), " unmatched:", sum(o["is_transaction"] is None for o in out))
# 1 exact duplicates across files (same sender+body+time)
k = collections.Counter((o["sender"][-9:], o["sms_dt"], o["body"]) for o in out)
print("exact duplicate SMS across/within files:", sum(v-1 for v in k.values() if v > 1))
# 2 balance reconciliation for templates that print a running balance
bal_t = {"IOB_SB_DRCR", "BOB_TRANSFERRED", "BOB_CREDITED_THRU", "BOB_DR_CR", "BOB_DEBITED_TRF", "BOB_UPI_CREDITED", "BOB_CREDITED_FROM", "BOB_ATM_WITHDRAWN", "HDFC_DEPOSIT", "HDFC_ATM_WITHDRAWN", "SBI_ATM_WITHDRAWN", "SBI_UPI_CREDIT_NARR", "SBI_CASH_DEPOSIT"}
seen = set(); acc = collections.defaultdict(list)
import datetime
for o in tx:
    if o["template"] in bal_t and o["balance"]:
        key = (o["sender"][-9:], o["sms_dt"], o["body"])
        if key in seen: continue
        seen.add(key)
        t = datetime.datetime.strptime(o["sms_dt"], "%d-%m-%Y %H:%M:%S")
        acc[(o["bankName"], o["accountLast4"] or "?")].append((t, o))
ok = bad = 0; badrows = []
for a, L in acc.items():
    L.sort(key=lambda x: x[0])
    for (t0, p), (t1, c) in zip(L, L[1:]):
        exp = D(p["balance"]) + (D(c["amount"]) if c["type"] == "INCOME" else -D(c["amount"]))
        if exp == D(c["balance"]): ok += 1
        else: bad += 1; badrows.append((a, p["balance"], c["type"], c["amount"], c["balance"], str(D(c["balance"]) - exp), c["template"]))
print(f"balance chain checks: {ok} consistent, {bad} breaks ({100*ok/max(1,ok+bad):.1f}%)")
for a, L in acc.items(): print("   account", a, "rows", len(L))
gaps = collections.Counter(r[6] for r in badrows); print("   breaks by template:", dict(gaps))
for r in badrows[:12]: print("   ", r)
# 3 sanity: amount positive, date present
print("missing txn_date:", sum(1 for o in tx if not o["txn_date"]), " zero/neg amount:", sum(1 for o in tx if D(o["amount"]) <= 0))
print("type counts:", dict(collections.Counter(o["type"] for o in tx)))
print("non-txn reasons:", dict(collections.Counter(o["non_txn_reason"] for o in out if o["is_transaction"] is False)))
