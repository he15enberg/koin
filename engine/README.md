# Koin engine: Indian bank SMS → structured transactions (Python core engine)

A clean-room Python engine with PennyWise's core architecture:
- sender dispatch to per-bank parsers
- non-transaction filtering
- field extraction
- a generic fallback for unknown banks
- dedupe
- categorisation

It is written from scratch: no PennyWise (AGPL) code was copied. Templates come from your own SMS ground truth.

## Use

```bash
cd engine
# one SMS
python -m koin parse "Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 612345678901 Not You? Call 1800…" --sender VM-HDFCBK-S
# whole exports (Bankbox .xlsx, or .tsv / .jsonl)
python -m koin run "../data/raw/Bankbox_*.xlsx" --out ../data/output --own-name "YOUR NAME"
# tests (268): ground truth, 44 PennyWise bug-hunt repros, regressions, unseen banks, dedupe/categories,
#              108 real-format SMS from 3 MIT projects (tests/data/external_real_format.json), English-gap fixes, keywords
python -m pytest tests -q
python ../tools/eval_generic.py     # generic extractor alone, templates off (needs the private ground truth)
python ../tools/download_datasets.py && python ../tools/bench.py   # external datasets; see ../docs/datasets.md
```

`run` writes these files to `--out`:

| File | Contents |
|---|---|
| `transactions.jsonl` / `.csv` | unique transactions |
| `rejected.csv` | non-transactions, with a reason |
| `duplicates.csv` | dropped duplicates, with a reason and `duplicate_of` (the kept `txn_id`) |
| `bills.csv` | bill / due reminders read from SMS (kind, biller, amount due, minimum due, due date, card/account) |
| `balances.csv` | every balance an SMS reported (bank, account, balance / available / card limit, time), oldest first |
| `summary.json` | per month and per category totals, counts |

Python API:

```python
from koin import parse, run, Sms
r = parse(Sms(body, sender, timestamp_ms))
r.transaction   # ParsedTransaction, or None
r.rejected      # Rejected(reason=...), or None
r.bill          # BillDue when the SMS is a bill/due reminder (still rejected as a transaction)
r.balance       # BalanceSnapshot when the SMS only reports a balance
```

**Scope.** Koin is only the SMS → data engine. Storage, user corrections, budgets, recurring detection, reminders, charts and splits belong to the app.

**What each transaction carries for the app:**

| Field | Meaning |
|---|---|
| `txn_id` | Stable ID of the source SMS (sender + body + time). Re-scanning the inbox gives the same ID, so the app never imports a transaction twice. |
| `direction` | `debit` or `credit` |
| `category` | A default category; the user can override it in the app |
| `payee` / `payee_type` | A clean display name ("Swiggy", "Ramesh Kumar", "UPI •3210", "Paytm QR merchant") and `merchant` / `person` / `unknown` |
| `merchant`, `vpa`, `reference`, `account_last4`, `balance`, `credit_limit`, `channel`, `txn_date`, `sms_body`, `confidence` | Raw facts read from the SMS |
| `bank_name` / `reported_bank` | The account's real bank. When a UPI app reported it (an SBI UPI SMS about an HDFC account), the app is kept in `reported_bank`. |

## Pipeline (per SMS)

1. **Normalise.** NFKC folds styled Unicode (𝗌𝗉𝖾𝗇𝗍 → spent) and whitespace is collapsed. Input over 16 KB is refused.
2. **Sender dispatch.** The DLT header core (`AD-HDFCBK-S` → `HDFCBK`) is matched to a bank (`banks.py`, 27 banks).
3. **Exact templates.** 41 per-bank templates (HDFC 11, IOB 7, BoB 8, SBI 7) must match the whole message. A match is certain (confidence 1.0).
4. **Sender gates.** RBI advisories, personal phone numbers, and `-P`/`-G` senders are rejected.
5. **Content filter** (`filters.py`).
   - Reject reasons: otp, transfer_confirmation, collect_request, failed, pending, future_debit, reminder_due, emi_or_conversion, blocked_not_debited, reward_points, advisory, promo, service_alert.
   - A **reversal/refund credit is never dropped as "failed"**.
6. **Generic extractor** (`generic.py`), for any bank.
   - Footers are stripped before reading the merchant.
   - Balance- and limit-labelled amounts are skipped.
   - Foreign-currency amounts are read (USD/EUR/…).
   - Card limit is kept separate from balance.
   - Investment detection is whole-word only.
   - Fallback results get confidence < 1.0.
7. **Date sanity check.** If the date printed in the SMS is more than 7 days from when it arrived, the arrival time is used and flagged.

## Batch steps (`pipeline.run`)

**Dedupe** (`dedupe.py`), in order:
1. Identical SMS.
2. Same full reference + amount + direction.
3. **IOB double-SMS merge**: the "SB-" SMS carries a 6-digit ref and balance; the "payee" SMS carries the full ref. They are merged into one row.
4. Same content hash (amount | direction | merchant | ref; no sender or body) within 5 minutes, **unless the two SMS report different balances** (then they are two real transactions, such as two ₹60 credits or two ATM withdrawals a minute apart).
5. **Card-bill payment pair**: HDFC acknowledges one payment twice ("received" on the day, "credited" about a day later, no ref). They are merged when the card, amount and printed date match and the SMS arrived within 3 days.

Two identical purchases hours apart are both kept.

**Self-transfer linking:** an outflow from one of your accounts matched to an inflow into another (same ref, or same amount within 10 minutes plus an own-name or own-account hint) is typed `TRANSFER`.

**Categorise** (`categorize.py` + `keywords.json`). Every transaction has a `direction`: `debit` or `credit`. Each direction has its own category list:
- **Debit:** Bills, EMI, Entertainment, Food & Drinks, Fuel, Groceries, Health, Investment, Shopping, Transfer, Travel, Other
- **Credit:** Salary, Refund, Rewards, Interest, Investment, Loan, Business, Bill Payment, Bank Deposit, Recharge, Reimbursement, A/C Transfer, Credit (the default)

The first match wins, in this order:
1. user rules
2. learned merchant → category (`--learned file.json`)
3. self-transfer: Transfer for the outgoing side, A/C Transfer for the incoming side
4. payee keywords (about 1,680 in `keywords.json`). Matching is whole-word, plurals included, and **the longest keyword wins** ("swiggy instamart" beats "swiggy"). VPA handles match by prefix (`swiggyupi@…`). A shop word glued to a name also counts ("SRIRAMSTORES").
5. ATM → Other
6. SMS narration keywords; footers are stripped first, and category order decides
7. a person-like payee → Transfer (debits)
8. otherwise Other (debits) or Credit (credits)

Edit `keywords.json` to extend it. `tests/test_keywords.py` checks that the category lists match the product spec and that no keyword is in two categories.

## Results on a private test set (6,386 real SMS from 4 banks, Jul 2023 to Feb 2026; not in the repo)

- 5,603 transaction SMS become **4,860 unique transactions**:
  - 540 IOB pairs merged
  - 201 same-reference duplicates removed. Most are **Bank of Baroda's own double SMS**, plus SBI and HDFC apps both reporting one UPI credit.
  - 2 HDFC card-bill payments acknowledged twice (merged)
  - 0 content duplicates: the 9 earlier "duplicates" had different balances, so they were real transactions and are now kept
  - 90 self-transfer pairs linked
  - 15 UPI-app SMS moved to the account's real bank
- 1,783 balance snapshots; bill reminders read from bill-due SMS
- 783 non-transactions rejected, each with a reason.
- Against the ground truth: **100% recall, 2 → 0 false positives**, and 100% on amount, type, account, reference and balance.
- **Generic extractor alone** (templates off): 100% recall, 0 false positives, 100% amount/type/reference/balance, 98.6% counterparty.
- Unseen banks (Kotak, PNB, Canara, IndusInd, Federal, IDFC, Yes, Indian Bank, Axis, ICICI forex) all pass in `tests/test_regressions.py`.

## Out-of-sample results (English)

| Set | Recall | False positives | Amount | Direction | Merchant |
|---|---|---|---|---|---|
| 108 real-format SMS (3 MIT projects) | 107/107 in tests* | 0 | 100% | 100% | ≥65% (ratchet) |
| tiny-aya English (809, synthetic) | 99.8% | 0% | 100% | 100% | 85% |
| FinnDot v4 Indian banks (11.2k, synthetic) | 100% | 0% | 100% | 100% | 85–100% |

\* 1 case is skipped: a Jio recharge receipt (not a bank). Another (an ICICI USD spend) is kept as a USD transaction by our convention.
Hindi and Hinglish are **out of scope**. Their non-transactions are still checked, and none is booked (0 of 1,235).

## Honest limitations

- The templates and part of the generic tuning were built from this same data, so the 100% figures are partly in-sample. The unseen-bank tests are the real out-of-sample check, but they are few (12 formats).
- Merchant is missing when the SMS doesn't name one (IOB "SB-" alone, BoB "to:UPI/…"). Those land in "Others".
- "Transfers to People" is a heuristic (a person-like name or a personal VPA).
- Categories are a starter keyword table; teach it with `Categorizer.learn()` or rules.
- Self-transfer linking needs `--own-name` for name-based matches. Reference-based matches work without it.
- 41 HDFC SMS carry a wrong year in the text. The date sanity check fixes them, but the private ground truth still holds the printed (wrong) date for those rows.
