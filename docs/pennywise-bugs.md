# Bug Report: PennyWise SMS engine, and the Koin Python engine

*2026-11-28.*

**Sources:**
- PennyWise `parser-core` @ `d2b2269`, tested two ways:
  - on the private 6,386 real SMS
  - with a 26-bug probe-confirmed hunt on synthetic SMS
- Koin, the clean-room Python core engine in `engine/`, tested against both.

## 1. Summary

| | PennyWise | Koin (ours) |
|---|---|---|
| Private 6,386 SMS: transactions found | 99.6% (missed 22) | **100%** (missed 0) |
| Your SMS: non-transactions booked as money | 2 (fake ₹25,000 income ×2) | **0** |
| Your SMS: amount / type correct | 99.9% / 99.6% | **100% / 100%** |
| Your SMS: reference / account correct | 72% / 71% | **100% / 100%** |
| Generic path only (no bank templates) | n/a | 100% recall, 0 FP, 100% amount |
| 26 hunted bugs (44 repro SMS) | 22 probe-confirmed, 4 static | **0 reproduce** (13 did on our first draft; all fixed) |
| Tests | 2,373 (2 doc-sync failures on Windows) | **78 / 78 pass** |

## 2. PennyWise bugs seen on YOUR real SMS

| # | Severity | Bug | Effect on the private test set |
|---|---|---|---|
| R1 | Critical | Your outgoing NEFT confirmation ("NEFT money transfer … has been credited to <you>") is booked as **income** | 2 × ₹25,000 fake income |
| R2 | Critical | No "Rs/INR" before the amount means the balance is read as the amount (BoB "credited with 100.00 … AvlBal:Rs 749.74") | 3 wrong amounts |
| R3 | High | Substring "bse" inside "observes" (IOB footer "IOB observes VAW 2025") marks the SMS as an investment | 24 transactions typed INVESTMENT |
| R4 | High | Missed: IOB net-banking/tax payments (11), HDFC UPI **reversals** (3, refunds lost), card-bill payment credits (4), SBCollect, SBI UPI credit narration, UPI Lite top-up, a BoB credit without "Rs" | 22 transactions missing |
| R5 | Medium | IOB "SB-" SMS: no account, no reference, merchant = "SB" | 1,305 SMS degraded |
| R6 | Medium | SBI "Refno" never extracted. BoB UPI ref stored as the merchant ("UPI/1059…") with the ref field empty | refs 46–59% on those banks |
| R7 | Low | No employer on HDFC salary credits; no payer on BoB "thru UPI/… by <payer>" | weaker categorisation |
| R8 | Low | Dedupe hash = md5(sender\|amount\|md5(body)): a changed footer gives a new ID | relies on fallback layers |

## 3. PennyWise bugs from the probe-confirmed hunt (synthetic SMS)

Paths are relative to `parser-core/src/main/kotlin/com/pennywiseai/parser/core/` unless they start with `app/`. All repros are replayed in `engine/tests/test_pennywise_bug_hunt.py`.

| # | Sev | Bug | Where | Koin |
|---|---|---|---|---|
| 1 | Critical | "ICICIB" contains "CIB", so **ICICI SMS fall through to the Egypt CIB parser**: a UPI debit is booked as income in Albanian lek (picked from "C**all**"); a loan promo becomes ₹5,00,000 income | `bank/CIBEgyptParser.kt:58-63`, `BankParserFactory.kt:216` | ✅ exact sender cores; no cross-country fallback |
| 2 | Critical | The "Rs" pattern runs before "INR", so "INR 500 debited … Avl Bal Rs.12,345" reads as 12,345 | `CompiledPatterns.kt:12`, `bank/BankParser.kt:281` | ✅ |
| 3 | Critical | Card refunds (Axis, Kotak, SBI Card) become CREDIT spends because of "Avl limit" | `AxisBankParser.kt:281`, `KotakBankParser.kt:234`, `SBIBankParser.kt:75-88` | ✅ |
| 4 | Critical | Paying a card bill from savings becomes a card spend; SBI also creates a phantom card | `AxisBankParser.kt:286`, `KotakBankParser.kt:239`, `SBIBankParser.kt:38-43` | ✅ (fixed in our draft) |
| 5 | Critical | Outgoing NEFT/IMPS confirmations ("credited to A/c … of NAME from your A/c", "credited to beneficiary", "received from your A/c") become income | `bank/BankParser.kt:315` | ✅ (fixed in our draft) |
| 6 | Critical | Bank parsers claim the group's insurer and broker senders (HDFC Life/ERGO/Sec, SBI Life/MF, Kotak Sec/Life, ICICI Lombard): premiums become income or double debits | `CompiledPatterns.kt:70`, `SBIBankParser.kt:18`, `KotakBankParser.kt:28`, `ICICIBankParser.kt:149` | ✅ (fixed in our draft: `NON_BANK_SENDERS`) |
| 7 | Critical | "paid" matches inside prepaid/postpaid/unpaid: cashback is inverted, an unpaid reminder and a NACH bounce are booked | `bank/BankParser.kt:145,311` | ✅ (bounce/unpaid fixed in our draft) |
| 8 | Critical | "debited" wins over "credited": "debited earlier … credited back" becomes an expense; Canara "Dr." anywhere means expense | `bank/BankParser.kt:307`, `CanaraBankParser.kt:202` | ✅ (fixed in our draft) |
| 9 | Critical | "declined … Amount not debited" is booked as a spend | `bank/BankParser.kt:307` | ✅ |
| 10 | Critical | "shall be / scheduled to be debited", "will be credited in 5-7 days", and IOB "will be debited for … mandate" are booked | `IndianOverseasBankParser.kt:161-180`, `bank/BankParser.kt:232` | ✅ (fixed in our draft) |
| 11 | Critical | Reward-points SMS book the spend threshold (₹50,000) as income or a spend | `bank/BankParser.kt:315`, `SBIBankParser.kt:86` | ✅ |
| 12 | Critical | "Rs..500.00" / "INR.500.00" read as 0.50 | `CompiledPatterns.kt:8` | ✅ |
| 13 | High | Substring OTP/promo filters drop real transactions (DOTPE, EDWIN, "discount"/"offers" in names; IOB drops anything with "request") | `bank/BankParser.kt:160-176`, `IndianOverseasBankParser.kt:165` | ✅ |
| 14 | High | bse→BSES power, sip→Gossip, kite, ipo→Tripod, folio→Portfolio, and any ACH/ECS debit become INVESTMENT | `bank/BankParser.kt:333-388` | ✅ |
| 15 | High | Any "reversal" means income, even "debited … towards Cashback Reversal" | `HDFCBankParser.kt:328` | ✅ |
| 16 | High | "transferred to your A/c … from NAME" becomes an expense | `SBIBankParser.kt:348` | ✅ (fixed in our draft) |
| 17 | Medium | IMPS to a third-party account becomes TRANSFER, hiding the spend | `ICICIBankParser.kt:97-121` | ✅ (TRANSFER only for linked own accounts) |
| 18 | Medium | Live receiver doesn't drop `-P`/`-G` senders; the inbox scan does | `app/…/SmsBroadcastReceiver.kt:704-771` vs `SmsScanClassifier.kt:113` | ✅ (single gate) |
| 19 | Medium | Amounts stored as TEXT and compared as strings ("1500.0" ≠ "1500.00"), so dedupe misses | `app/…/Converters.kt:29`, `TransactionDao.kt:893-951` | ✅ (Decimal compare) |
| 20 | Medium | Live dedupe ignores deleted rows, so deleted transactions come back | `SmsTransactionProcessor.kt:214` vs `ScanTransactionWriter.kt:200` | n/a (no app layer) |
| 21 | Medium | "Cr. INR 3000" credits (Canara/Axis) missed | `CanaraBankParser.kt:12` | ✅ |
| 22 | Medium | "Charges of Rs.5.90 … for IMPS of Rs.25,000" reads 5.90 | `bank/BankParser.kt:281` | ⚖️ we also read 5.90. We think that's **correct**: the fee is what this SMS debits, and the IMPS has its own SMS |
| 23 | Low | Balance enquiry saved as a ₹0 expense | `app/…/ParsedTransactionMapper.kt:31` | ✅ (rejected as `balance_info`) |
| 24 | Low | Cleanup groups by account but the matcher treats a blank account as a wildcard | `TransactionDeduplication.kt:120/167` | n/a |
| 25 | Low | "Rs.1.5 lakh" read as 1.5 | `CompiledPatterns.kt:8` | ✅ (fixed in our draft) |
| 26 | Low | Junk merchants ("Rs", "your Kotak A/c XX1234", "A/c"); IDFC card spend typed EXPENSE | IOB/base patterns | ✅ |

**Root causes behind most rows:**
- plain `contains()` / substring matching for keywords and sender IDs
- the first verb wins, rather than the verb that describes the user's side
- "credit card" anywhere means a card spend
- the shared safety checks (failed, future, OTP) live in the base class but are skipped or duplicated per bank

**Coverage gaps (not bugs):** no PennyWise parser claims Karur Vysya, RBL, Citi, Bank of Maharashtra, Ujjivan or Paytm Payments Bank senders. Koin's generic path handles any sender.

## 4. Bugs found and fixed in Koin during this work

| Bug in our own draft | Fix |
|---|---|
| 13 of 44 hunted repros reproduced in our generic path (#4, 5, 6, 7, 8, 10, 16, 25) | scoped transfer-confirmation and bounce rules; future tense "will/shall/to be"; `NON_BANK_SENDERS`; reversal and "transferred to your" direction; lakh/crore; no phantom card |
| IOB "SB-" non-UPI narration swallowed the branch name as the merchant | take only the bracketed narration |
| BoB narration (e.g. card annual fee) was stored as a reference in the ground truth | moved to merchant |
| Foreign-currency card spend ("USD 11.80 … Avl Limit INR 17,95,899.53") was rejected | parsed as USD 11.80, CREDIT, limit kept separate |
| 2 false positives (PayZapp "SAVE up to Rs.12,000", "New limit: Rs.5,00,000") | promo/service rules |
| **HDFC printed the wrong year** on 41 SMS ("28/12/26" for 28-Dec-2025) | date sanity check: text date more than 7 days from receipt → use receipt time, flagged `sms_timestamp_body_date_implausible` |
| Shell-escaping corrupted two regexes (`\b` → backspace) while patching | repaired; tests cover it |

## 5. Facts about your banks discovered along the way

- **IOB and Bank of Baroda both send two SMS per transaction.** Koin merges them: 537 IOB pairs, plus about 157 BoB pairs via the shared UPI ref. So 5,603 transaction SMS are really **4,856 transactions**.
- SBI's UPI app and HDFC both report the same incoming UPI credit (13 pairs), and these are merged. PennyWise has a hardcoded "prefer non-SBI" hack for this same effect.
- 89 self-transfer pairs between the owner's own accounts are typed TRANSFER, not spend or income.

## 6. Open issues and limitations (Koin)

- **Partly in-sample results.** The templates and some generic tuning came from the private test set, so the 100% figures are optimistic. The unseen-bank checks are 12 formats plus 44 hunt repros, all passing, but they are small.
- **Missing merchants.** No merchant when the SMS names none (unpaired IOB "SB-", BoB "to:UPI/…"); these land in "Others" (≈₹9.1 lakh).
- **Heuristic categories.** "Transfers to People" is a heuristic, and the keyword table is a starter. Use `Categorizer.learn()` or rules to improve it.
- **Not built:** the app layer (live SMS capture, storage UI, budgets), as requested.

## 7. Files

| Path | What |
|---|---|
| `engine/` | koin package, CLI, 78 tests, README |
| `data/output/` | parsed private data (git-ignored) |
| `data/ground_truth/` | 6,386 labelled SMS and the PennyWise comparison (git-ignored) |
| `docs/architecture.md` | original PennyWise vs kharcha-core analysis |
| `docs/pennywise-bugs.md` | this file |

`data/` (raw exports, ground truth, engine output) holds real financial data. It is git-ignored and must never be committed.
