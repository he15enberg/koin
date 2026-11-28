# Public Indian bank SMS datasets: verification report (2026-11-28)

I downloaded all 7 sources into `external/datasets/` (fetch them with `python tools/download_datasets.py`), checked every label against its SMS text, and ran Koin (as-is, no changes) on each.
Scripts: `tools/eval_ext.py`, `tools/bench.py`.

## Update: after the English fixes (same day)

Scope is now English only. Hindi and Hinglish are out of scope, but their non-transactions are still checked for false positives.
Scores below come from `bench.py`, with our conventions applied:
- tiny-aya "failed" rows count as non-transactions.
- FinnDot is deduplicated, with the PennyWise-derived `parser/` rows dropped.

| Set | Recall before → after | False positives | Amount / direction | Merchant before → after |
|---|---|---|---|---|
| tiny-aya English (809) | 73.4% → **99.8%** | 0.6% → **0%** | 100% / 100% | 65.5% → 84.8% |
| FinnDot v4, top-10 Indian banks (10,457) | 61.8%* → **100%** | 0% | 100% / 100% | 67.8% → 84.8% |
| FinnDot v4, other Indian banks (717) | 100% | 0% | 100% / 100% | 99.7% |
| FinnDot v4, foreign banks (1,148) | 0.4% → **100%** | 0% | 100% / 100% | 0% → 97% |
| Non-English non-transactions (1,235) | n/a | **0%** | n/a | n/a |
| 108 real-format SMS (pytest) | 7 failing → **all pass** | 0 | 100% / 100% | ratchet ≥ 65% |

\* The "before" figure for FinnDot top-10 included the Hindi and Hinglish templates.

**The private test set is unchanged:** 6,386 SMS → 4,856 transactions, an identical `summary.json`. The generic-only check is still 100% recall with 0 false positives.

**What was fixed** (tests in `engine/tests/test_english_fixes.py`):
- glued tokens ("1,61,300received")
- promo footers stripped before filtering
- "<payee> has received … from your A/c" is now a debit
- "debited … has been reversed" is now a credit
- new verbs: Payment Successful, executed, withdrawal, txn/transaction of, card payment to, has a credit
- "Rupees"
- `$` / `€` / `£`, and currency codes glued to the number
- Indic digits
- the mandate-created rule broadened
- Hinglish future tense ("debit honge")
- "CC xx1234" and "Bank XX1234" accounts
- IMPS/NEFT ref context
- merchants: `UPI/NAME/`, "for X executed", "NEFT-NAME", "from X credited"; channel words are never a merchant

**Still open:**
- refs that are letters only ("Ref MGCUGZHXDM")
- loan numbers as refs
- foreign "Available $…" balances
- merchant still ~85%
- IOB account forms like `0683xxxxxxxxx70` (already open before)

## Verdict

| Source | Size (unique SMS) | Real? | Label quality | Worth using? |
|---|---|---|---|---|
| **FinnDot v4** (HF, Apache-2.0*) | 16,889 (29k rows, 42% are duplicate copies across splits) | Synthetic | Clean (0 conflicts, amounts always in the text), but **only 33 templates for the 10 main Indian banks**: the same sentence with the bank name swapped, and the same 5 account numbers and ~8 merchants everywhere. A few wrong negatives (see below). | **Yes, as a regression set** (formats + Hindi/Hinglish), **not** as an accuracy benchmark |
| FinnDot v1 (HF) | 9,651 | Synthetic | Same as v4 | **No**: 97% already in v4 (only 300 extra) |
| **tiny-aya** (HF, CC-BY-4.0) | 2,364 (+44 hand-written challenge) | Synthetic, made-up bank names | Good and diverse (111 templates, en/hi/hinglish, noise, OOD split). The "mismatches" were Devanagari digits, not errors. **Labels failed/reversed payments as transactions** (status field), unlike us. | **Yes**: the best stress test, especially for Hindi and messy formats |
| **harshsingh fixtures** (MIT) | 67 (40 txn, 27 ignore) | Masked real formats | Very good: expected fields plus ignore reasons | **Yes**: copy as tests |
| **KaasuPilot** (MIT) | 19 (13 txn, 6 reject) | Real-format | Very good | **Yes**: copy as tests |
| **txnparse** (MIT) | 22 | Mixed; SBI samples cite real public issues | Good | **Yes**: copy as tests |
| transaction-sms-parser (MIT) | **1** example row | n/a | n/a | **No**: no data |

\* **Licence caution:** 172 FinnDot rows have template ids `parser/Test…Parser/N`, which looks like PennyWise's (AGPL) parser test fixtures relabelled as Apache-2.0. Keep those rows out of anything we commit or ship.

## Koin scores (no changes; out-of-sample)

| Source | Recall | False positives | Amount | Direction | Account | Ref | Balance | Merchant |
|---|---|---|---|---|---|---|---|---|
| KaasuPilot | 92.3% (12/13) | 0/6 | 100% | 100% | 100% | 100% | 100% | 91.7% |
| txnparse | 90.9% (20/22) | n/a | 100% | 100% | 100% | 100% | 80% | 56% |
| harshsingh | 95.0% (38/40) | 1/27 | 100% | 100% | 96% | 95% | n/a | 71% |
| tiny-aya, English | 62% | 0.8% | 99.4% | 99.7% | | | | |
| tiny-aya, Hinglish | 17% | 9.9% | | | | | | |
| tiny-aya, Hindi | **0%** | 0% | | | | | | |
| FinnDot v4, main 10 Indian banks | ~62% | 0% | 100% | 100% | 97.7% | n/a | 99.9% | 70% |
| FinnDot v4, foreign banks (UAE/US/Nepal) | ~0–1% | | | | | | | |

**How to read this:**
- **Amount and direction are essentially always right when Koin accepts an SMS.**
- **The real gap is recall on unseen wording, plus merchant names.**
- FinnDot's ~38% misses come from just 4 templates (×10 banks): "Payment Successful! … via NetBanking", "Rupees 1.00 debited", Hindi, Hinglish.

## Real Koin gaps these datasets exposed (to fix)

1. **No Hindi/Devanagari or Hinglish** support ("debit hue", "credit hua", "काटे गए", "जमा हुए"; Devanagari digits).
2. **Missing verbs and phrasings:**
   - "charged"
   - "was used for"
   - "Payment Successful! INR x from A/c to Y"
   - "Rupees 1.00 debited"
   - "TXN OF RS"
   - "Cash withdrawal of"
   - "AutoPay … executed"
   - "RTGS … is successful"
   - "received in A/c"
   - SBI "has a credit by Transfer"
   - SBI Card "Transaction of Rs … on your SBI Credit Card"
3. **Promo tails kill real transactions.** "Earn 2X reward points…" or "Get 5% cashback up to Rs.100" causes a rejection as promo/reward, or the amount is read as 100.
4. **Direction bug:** "<Payee> has received Rs N from your A/c" is booked as INCOME. It is a debit (Federal Bank).
5. **Hinglish future tense** "debit honge" is booked as a transaction.
6. **Foreign currency glued to the number** ("USD50.25", "AED26.80", "$22.07", "NPR"). Only matters if non-INR banks are in scope.
7. **Merchant extraction on new layouts (~70%):**
   - "Info- NEFT/ACME"
   - "; ZOMATO credited" (ICICI)
   - "via Debit Mandate for X"
   - "For IMPS -NAME-"
   - "to a/c **1004"
8. **Edge cases worth a decision:**
   - "Net interest … paid on your Deposit" (income?)
   - an insurer payout via an HDFCBK sender
   - a BOBCARD bill payment received

## FinnDot label issues found

- "Jerry Joseph has received Rs 6000 from your A/c" is labelled **not a transaction**. It is an outgoing NEFT.
- "Survival Benefit payout … credited to your bank a/c" and "Net interest INR 248.07 paid on your Deposit" are labelled not-a-transaction. Both are arguably income.
- The EPF passbook SMS is labelled as a debit.
- Card spends are typed "CREDIT", the PennyWise convention.

## Recommendation

1. Add the **108 real-format cases** (harshsingh + KaasuPilot + txnparse) to `engine/tests` as an out-of-sample suite.
2. Use **tiny-aya** (all splits + challenge) as the main stress benchmark. Map its failed/reversed rows to our convention before scoring.
3. Use **FinnDot v4 deduplicated, minus the `parser/` rows** as a format-coverage regression set.
   - Do not quote its percentages as real-world accuracy (only 33 Indian templates).
4. Fix gaps 1–5 first (biggest recall wins), then re-score.
5. Still needed: **real SMS from other banks**. None of these replaces that.
