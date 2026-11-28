# Indian Bank-SMS Parsing: PennyWise vs kharcha-core

*Research date: 2026-11-28. Both repos were cloned shallow into `external/` (git-ignored) and left unmodified. Tests and probes ran on scratch copies.*

| | **PennyWise** (`sarim2000/pennywiseai-tracker`) | **kharcha-core** (`AkashPriyadarshii/kharcha-core`) |
|---|---|---|
| Commit analysed | `d2b2269`, 2026-11-28 (very active) | `b6adefd`, 2026-10-09 (single squashed commit) |
| Language | Kotlin (KMP: JVM + iOS) | Rust 2021 (+ uniffi Kotlin bindings) |
| Licence | **AGPL-3.0**, plus a trademark notice (`TRADEMARKS.md`) | **MIT** |
| Parser size | `parser-core/`: 379 `.kt` files, ~32k LOC main, **179 parsers / 26 countries / 58 India** | `src/`: ~2.0k LOC, **1 generic parser** |
| Tests (run by me) | **2,373 run: 2,370 passed, 2 failed, 1 skipped** (JDK 21, Gradle 9.8.2). Both failures are doc-sync tests (`SupportedBanksDocTest`, `BankSamplesDocTest`), not parser bugs. The content matches line by line, so it is a Windows whitespace/line-ending artefact. | **87 / 87 pass** (27 unit + 16 notification + 44 parity), rustc 1.100 in Docker. The README still says "76 tests". |

In this report, "PW" means `pennywiseai-tracker/` and "KC" means `kharcha-core/`.

---

## 1. Architecture and core logic

### 1.1 PennyWise

There are two layers:
- **`parser-core`**: pure Kotlin, no Android dependencies. Text goes in, a `ParsedTransaction` comes out.
- **`app`**: Android ingestion, deduplication, categorisation and Room storage.

#### Raw SMS ingestion (app)
There are three entry points:
- **Live receiver:** `app/.../receiver/SmsBroadcastReceiver.kt`, registered for `SMS_RECEIVED` at priority 999 (`app/src/main/AndroidManifest.xml:212`).
  - Multipart messages are joined per sender, keeping the earliest timestamp (`:715-728`).
  - It then calls `data/manager/SmsTransactionProcessor.processAndSaveTransaction` (`:771`).
- **Inbox scan:** `worker/OptimizedSmsReaderWorker.kt`, a one-time WorkManager job (there is no periodic scan).
  - It reads `Telephony.Sms.CONTENT_URI` for inbox rows with `DATE >= start`, plus RCS from `content://mms` (`worker/smsscan/SmsMessageSource.kt:131-189`).
  - The default lookback is 3 months. Incremental scans start at `max(min(lastScan, now−3d), periodLimit)` (`data/manager/SmsScanParamsCalculator.kt:27-62`).
  - N−1 parser coroutines feed one saver coroutine.
- **Bank-app notifications:** `receiver/BankNotificationListenerService.kt:51-130`. Allow-listed package names are mapped to a sender alias, then go through the same parsers.

#### Filtering
**App level, scan path only** (`worker/smsscan/SmsScanClassifier.kt:78-131`):
- DLT senders ending in **`-P` (promotional) or `-G` (government) are dropped** before any parsing.
- If no parser claims the sender, the SMS goes to the `unrecognized_sms` table only when the sender ends in `-T`/`-S`, or the body shows a currency amount.
- If a parser returns `null`, the SMS is discarded.

**Parser level** (`PW parser-core/.../bank/BankParser.kt`):
- `parse()` (`:65`) runs `isTransactionMessage` → `extractAmount` → `extractTransactionType`, then fills the remaining fields.
- `isNonTransactionMessage()` (`:156-275`) is the shared rejection list:
  - OTP and "one-time password"
  - promos: `offer`, `discount`, `win `
  - collect/payment requests
  - ASBA/IPO blocks, e-voucher delivery notices, convert-to-EMI offers
  - "will be (auto-)debited"
  - "due on" without a completed verb, and other reminders
- `isTransactionMessage()` (`:136`) then requires one of 8 verbs (debited, credited, withdrawn, deposited, spent, received, transferred, paid).
- Indian parsers add mandate and future-debit gates (`bank/BaseIndianBankParser.kt:40-56`) and a balance-only detector (`:134`).
- HDFC adds bill-alert and NACH-processing gates (`bank/HDFCBankParser.kt:493+`).

> **Gap: failed/declined UPI is not filtered in the base class.**
> - `FinancialMessageSafety.hasExplicitFailure` (`bank/FinancialMessageSafety.kt`) exists, but only the Saudi and El Salvador parsers use it.
> - SBI, ICICI, Axis and Kotak have no failure check at all.
> - The probe in §5 confirms it: two failed-UPI SMS were booked as ₹500 expenses.

#### Bank detection
- `bank/BankParserFactory.kt:10` holds an **ordered list of 179 parsers**. Each parser's `canHandle(sender)` matches the DLT header, for example HDFC `^[A-Z]{2}-HDFCBK.*$` (`CompiledPatterns.kt` `HDFC.DLT_PATTERNS`) or SBI `contains("SBI")`.
- `parse()` (`:216`) tries **every** parser that claims the sender, in registration order, and returns the first non-null result ("content-aware dispatch"). Comments throughout the list record ordering bugs, e.g. NSBI before SBI, HDFC MF before HDFC.
- The bank name comes from the parser that matched, never from the body text.

#### Field extraction
The defaults are in `BankParser`, with patterns in `CompiledPatterns.kt`. Banks override methods freely.

- **Amount** (`:279`):
  - First, `CREDIT_LIMIT_CLAUSE` (`:22`) masks out "Avl Limit INR …" text.
  - Then the first match of `Rs`, `INR` or `₹` + number wins. The leading digit is optional, so "Rs..6" parses.
  - The value is a `BigDecimal`.
- **Type**: keyword ladder (`:298`).
  - Investment is checked first (`:329`): Groww, Zerodha, NSE, "SIP", ACH/NACH not to a lender, and so on.
  - Then debited/withdrawn/spent/… → `EXPENSE`, and credited/deposited/received/refund → `INCOME`.
  - Banks add `CREDIT` for card spends. HDFC does this on `BLOCK CC/PCC` (`HDFCBankParser.kt:333`).
  - `TransactionType` also has `TRANSFER`, `INVESTMENT` and `BALANCE_UPDATE`.
- **Merchant**: generic `to|from|at|for … (on|at|Ref|UPI)` patterns, followed by `cleanMerchantName` (`:608`), which strips "(…)", "Ref No…", dates, "UPI…", PVT LTD, etc.
  - HDFC's `extractMerchant` (`HDFCBankParser.kt:39-310`) is **about 270 lines of if-chains**, one per template: card "At … On", reversal "By X   000", NEFT `Cr-IFSC-NAME`, salary, `Info: UPI/…`, VPA `(Name)`, mandate, "towards", "For:".
- **VPA**: there is **no dedicated field**. A VPA is either turned into a merchant (HDFC `VPA_WITH_NAME`/`VPA_PATTERN`) or rejected as a merchant (`isValidMerchantName` refuses anything containing `@`).
- **UPI ref**: `Reference.GENERIC_REF` / `UPI_REF` / `REF_NUMBER`, with per-bank overrides (HDFC `UPI_REF_NO` `\d{12}`). It is stored as `reference`, with no UPI-vs-other distinction.
- **Account last 4**: seven generic patterns plus date and year guards (`isValidAccountLast4`).
- **Balance**: `Balance.*` patterns.
- **Available limit**: kept **separate** in `creditLimit`, and only for `CREDIT` (card) transactions.
- **Date**: **not extracted from the body.** `timestamp` is the SMS timestamp passed in.
- **Currency**: `transactionCurrency()` and `accountCurrency()`. ICICI handles "USD 11.80 spent … Avl Limit INR".

#### Fallbacks for SMS no parser claims
- `GenericTransactionExtractor.kt:26` scores a suggestion out of 100:
  - base 50 for an amount plus a direction verb
  - +20 for a last-4, +20 for a merchant, +10 for a balance
  - it rejects personal phone-number senders and `FAILED` wording
- `MessageTemplate.kt:85-142` is **teach-by-tapping**: the user marks the amount, merchant and account on one example, and later SMS from that sender are matched against the stored shape.
  - No regex is ever compiled from user input.
  - Matches are only *drafted* for the user to confirm.

#### Dedupe
Dedupe lives in the app; only the hash comes from parser-core.

1. **Hash** (`ParsedTransaction.kt:33`): `md5(sender | amount(2dp) | md5(smsBody)[0:16])`.
   - Room enforces `UNIQUE(transaction_hash)` with `INSERT … IGNORE` (`app/.../entity/TransactionEntity.kt:14`, `dao/TransactionDao.kt:315`).
2. **Same raw body + sender**, including soft-deleted rows (`TransactionDao.kt:568`). This also self-heals rows stored with known parser bugs (`data/manager/TransactionDeduplication.kt:21-34`).
3. **SMS ↔ app notification**: same amount within ±2 minutes, other channel, same bank, currency, merchant and account (`TransactionDeduplication.kt:64-97`).
4. **12-digit UPI reference** + type, currency and amount within 24 hours. This runs **on the scan path only**. It prefers the non-"State Bank of India" row, a Google-Pay-specific hack (`:36-57`, `:99-111`).
5. **Post-scan cleanup** (`worker/smsscan/SmsScanCleanup.kt:30-99`).

**Weaknesses:**
- The body hash breaks whenever a footer changes. My probe confirms this: the same HDFC SMS with "-HDFC Bank" appended gets a different ID.
- The hash includes the *parsed* amount, so a parser fix changes it.
- The live and scan save paths are near-duplicates that have drifted apart.

#### Categorisation (app)
Steps run in this order:
1. **Keyword default** from `shared/.../domain/mapping/SharedCategoryMapping.kt`.
   - Ordered rules: Tax → Bank Charges → CC Payment → Food → Groceries → … → Travel → "Others".
   - Hardcoded keyword sets at `:25-878`. Single words match on word boundaries; phrases match as substrings.
   - Income goes by substring: salary, refund, cashback, interest, dividend.
2. **Learned `merchant_mappings`**: exact merchant name, case-insensitive (`data/repository/MerchantMappingRepository.kt:59-80`). Written when the user re-categorises (`domain/usecase/LearnCategoryUseCase.kt:71-87`).
3. Optional routing of ATM withdrawals to a cash wallet.
4. **User `RuleEngine`** (`domain/service/RuleEngine.kt:25-103`): priority-ordered, chained rules.
   - Conditions: amount, merchant, SMS text (regex), bank, time, and more.
   - Actions: SET, APPEND, TAG, **BLOCK**.

There is **no ML or LLM in categorisation**. The on-device Qwen model is used only for chat.

#### Storage (app)
- Room `transactions` table: amount `BigDecimal`, the raw `sms_body` and `sms_sender`, `reference`, `balance_after`, `transfer_pair_id`, a soft-delete flag, and more.
- Also `unrecognized_sms` (unique on sender + body, pruned after 30 days), `merchant_mappings`, `rules`, `account_balances`, cards and subscriptions.
- Debit/credit **transfer pairing is manual**.

### 1.2 kharcha-core

This is a deliberately small, **pure-function core**: no I/O and no database. The caller owns ingestion and storage.

#### Raw text in
- `engine::parse(sms_body, sender, ts_ms)` (`KC src/engine.rs:76`) is the only entry point, used for SMS, push notifications and email bodies alike.
- It rejects input over 16 KB.
- A WhatsApp/Telegram promo guard drops "credited + wallet/cashback" messages that have no banking anchor (`:80-93`).
- `parse_batch` (`:116`) caps a batch at 10,000 items.

#### Filtering
`non_transaction::is_non_transaction` (`src/non_transaction.rs:94`) is **one big case-insensitive alternation** (`:21-88`) in seven groups:
1. Telecom recharge
2. Bills, statements and dues
3. OTP and security codes
4. Loans, offers, gamification and voucher promos
5. Requests, collect, pending/initiated, "will be debited", UPI Lite top-up
6. **failed / declined / cancelled / timed out / rejected / blocked**
7. Order and delivery notices, login alerts

There is one escape hatch: "mandate created" plus a debit verb is still kept.

This filter is **much broader than PennyWise's**, but it is substring-blind. Any message containing "failed", "pending" or "processing" is dropped, *including a reversal credit of a failed transaction* (probe in §5).

#### Bank detection
- There is **no per-bank parsing**.
- `resolve_bank_from_sender` (`engine.rs:41`) strips the DLT circle prefix and maps about 19 banks by substring.
- `BANK_NAME_RE` (`parser.rs:150`) also picks a bank name out of the body.
- The name is only used to fill the `bank_name` field.

#### Field extraction
Everything is in `parse_upi_notification` (`src/parser.rs:324`).

- **Amount** (`:339`):
  - The first `₹|Rs|INR` + number whose prefix is **not** a balance/limit label (`BALANCE_PREFIX_RE`) wins.
  - Then the trailing form "500 Rs".
  - Then a contextual form ("debited by 75.0"), which sets `needs_review`.
  - Values are `i64` **paise**, parsed exactly without floats (`src/money.rs:11`).
- **Direction** (`:382`):
  - `RECEIVE_RE` vs `SPEND_RE`. A message with neither is treated as "chat" and returns `None`.
  - Spend wins unless an explicit incoming phrase is present ("paid you", "credited to your a/c", "refund", "received from").
  - The output is a boolean `is_income`. There is no card/credit, transfer or investment type.
- **Merchant**: a priority chain of about 12 regexes (`:412-588`):
  - UPI Circle
  - bank narration `UPI/DR/<ref>/<NAME>` (this also sets the ref)
  - GPay "· Name ·"
  - `Info:`, mandate, refund
  - income-sender patterns
  - card-via-UPI, recipient "to/at", direct payee, wallet brand
  - fallback "from/towards/for", which sets `needs_review`
  - ATM override

  `clean_merchant` (`:266`) turns VPAs into names: `paytmqr*` → "Paytm Merchant", `+91` mobile → 10 digits, and `swiggy.orders@icici` → "Swiggy".
- **VPA**: **no dedicated field**. As in PennyWise, it is folded into the merchant name.
- **UPI ref** (`:590`): labelled `UPI Ref/UTR/RRN/Ref/Txn ID` with 8–22 alphanumerics, otherwise a bare 12-digit number within 30 characters of "ref/utr/upi/txn".
- **Balance** (`:611`): `BAL_RE`. It **also matches "Avl limit"**, so a card's available limit becomes `balance_paise`.
- **Account** (`:616`): `a/c|acct|account|card|bank` + mask, plus bullet masks.
- **Payment method** (`:633`): UPI / UPI_LITE / UPI_CIRCLE / RUPAY_CC / CARD / CREDIT_LINE / INTERNATIONAL_UPI (forex note).
- **Date**: **not extracted.** The caller's `timestamp_ms` is used.

#### Dedupe
`dedupe::decide_capture` (`src/dedupe.rs:75`) returns `Insert`, or `Skip { backfill_ref }`. The gates run in order:
1. **Same UPI ref** (case-insensitive) on a live row → skip. Soft-deleted rows don't count.
2. **Same `content_hash` within ±5 minutes** → skip, and backfill the ref if the stored row lacked one.
   - The hash is FNV-1a over `amount_paise | is_income | lower(merchant) | lower(ref)` (`engine.rs:125`).
   - **Sender and body are excluded**, so footer changes and SMS-vs-push differences don't break it. My probe confirms the footer case.
3. **Same amount + direction within ±5 minutes** → skip only with evidence: the same hash, or both rows ref-less and unhashed. Two rows with *distinct* refs are always inserted.

The window is deliberately bounded, so two identical ₹150 Swiggy orders an hour apart both survive. The trade-offs are documented in the tests (`engine.rs` `sms_and_push_same_payment_dedupe_contract`).

#### Categorisation
- `categorize::categorize(merchant, rules)` (`src/categorize.rs:50`) does a word-boundary match on normalised text (`[a-z0-9 ]`), so "vi" won't match "service".
- Priority: **"learned" rules beat "builtin" rules, and the longest pattern wins**.
- **No rule table ships with the crate.** The caller supplies the rules.

#### Storage
None. `ExistingRow`, `TxRow` and `filter.rs` are caller-mapped views. `split.rs` adds bill splitting and debt simplification.

#### Provenance note
- The README and code comments refer to a "legacy Kotlin parser `BankParserFactory`", a "190-bank fleet" and "md5(body)" hashing (`engine.rs:2-12`, `dedupe.rs:15`). That matches PennyWise exactly, so the parent *kharcha app* apparently embedded a PennyWise-like fleet.
- The crate itself states it is a port of kharcha's own Dart parser (`CLAUDE.md`: "No third-party parser code").
- I found no PennyWise code in it; the regexes and structure are unrelated. Treat it as MIT, but this is worth knowing if you ever pull from the parent kharcha app.

---

## 2. Side-by-side comparison and maturity assessment

| Stage | PennyWise | kharcha-core |
|---|---|---|
| Ingestion | Full Android: receiver, inbox scan, RCS, notification listener | None (pure function; caller feeds text) |
| Pre-filter | DLT `-P`/`-G` drop; per-parser keyword gates; **no generic failed check** | One broad regex (failed/pending/promo/recharge/…); **over-rejects** reversals |
| Bank detection | Sender-ID dispatch, 179 parsers (58 India), ordered list | Sender → name lookup (19 banks); generic parse for all |
| Amount | `BigDecimal`, credit-limit masking, per-bank overrides | `i64` paise, skips balance-prefixed amounts, contextual fallback flagged |
| Type | EXPENSE/INCOME/**CREDIT**/TRANSFER/INVESTMENT/BALANCE_UPDATE | `is_income` bool + `payment_method` |
| Merchant | Per-bank if-chains + generic; good on the big banks | One generic chain; footer phone numbers leak in (§5) |
| VPA | Folded into merchant or rejected; not stored | Folded into merchant (good VPA→name cleanup); not stored |
| UPI ref | Per-bank + generic; misses some ("Refno", Canara narration) | Strong (labelled + bare 12-digit + `UPI/DR/<ref>/`) |
| Balance / limit | Separate `balance` and `creditLimit` ✔ | Limit conflated into balance ✘ |
| Date from body | ✘ (SMS timestamp) | ✘ (caller timestamp) |
| Dedupe | Body-hash + 4 app layers; fragile, path drift | Ref → content-hash(window) → amount window; clean, footer-proof |
| Categorise | Keyword table + learned merchant map + rule engine | Matcher only (learned > builtin, longest wins); no table |
| Storage | Room, raw SMS kept, unrecognized table | None |
| Unknown formats | Generic extractor (confidence) + teach-by-tap templates | `needs_review` flag only |
| Tests | 2,373; per-bank suites; user-report regressions; 853-row golden TSV | 87; generic corpus (ASCII), dedupe contract tests |

### Maturity: my honest read

**PennyWise is production-grade and battle-tested, but also accreted.**

*In its favour:*
- Daily commits.
- Issue-numbered regression cases from real user reports (`parser-core/src/test/kotlin/SmsReportRegressionTest.kt`).
- 2.4k tests.
- `ios-parity.tsv`: 853 golden rows, 276 of them INR (sender, body, expected fields).
- Explicit handling of real edge cases: ASBA blocks, SmartEMI offers, the HDFC PIXEL `BLOCKPCC` footer, forex card spends.

*Against it:*
- Each parser is a long if-ladder (HDFC's merchant extraction alone is about 270 lines).
- Safety checks are copy-paste and inconsistent: failure detection exists in one helper but is missing from the Indian base class.
- Order-dependent dispatch is a standing source of bugs.
- Deduplication is a pile of patches (#703, #886, #911).

On the 16 probes it got the **fields** right more often (merchant, card type, limit), but booked **both failed UPIs as spends**.

**kharcha-core is early (v0.1.x), small, cleanly engineered, and generic-only.**

*In its favour:*
- Good hygiene: input caps, exact paise, panic-free FFI, documented audit/premortem decisions in `STATE.md`.
- The best dedupe design of the two.
- Better UPI-app and push-notification coverage (UPI Circle, UPI Lite, credit line on UPI, GPay "·" format).

*Against it:*
- No per-bank knowledge, so merchant extraction on bank SMS is weaker: it took footer helpline numbers as the merchant on the ICICI and HDFC probes.
- Its broad filter both over-rejects (reversal credits) and under-rejects (an HDFC cashback promo was booked as a ₹100 spend).
- Signs of an immature project:
  - one squashed commit
  - version drift (Cargo 0.1.4 / CHANGELOG 0.1.3 / README badge 0.1.2)
  - stale test counts
  - an unused `regex` dependency (compiler warning)
  - a heavily AI-agent-authored style
- Its corpus is about 60 hand-written rows, not user-reported failures.

---

## 3. Indian bank SMS formats covered (masked samples)

Every sample below comes from the repos' test suites, which are already anonymised; I masked the numbers further. Senders are shown in DLT form, `XX-BANKID-S`, where `-S` means service/transactional, `-T` transactional and `-P` promotional.

**PennyWise India coverage (58)**: AU SFB, Airtel PB, Amazon Pay (Juspay), Amex, Axis, Bandhan, BoB, BoI, CRED, Canara, Cashfree, Central BoI, City Union, DBS, Dept of Post, Dhanlaxmi, Equitas, Federal, Greater, HDFC, HDFC MF, HSBC, ICICI, IDBI, IDFC First, IPPB, Indian Bank, IOB, IndusInd, J&K, Jana SFB, Jio PB, JioPay, Jupiter, Karnataka, Kerala Bank, Kerala Gramin, Kotak, LazyPay, NSDL PB, Navi MF, OneCard, PhonePe Wallet, Pluxee, Punjab & Sind, PNB, SVC, Saraswat, Slice, South Indian, StanChart, SBI, Suryoday, TMB, UCO, Union, Utkarsh, Yes (source: `docs/supported-banks.json`).

**kharcha-core**: generic. The bank-name map covers HDFC, SBI, ICICI, Axis, Kotak, PNB, BoB, Canara, Union, IDFC, IndusInd, Federal, Yes, Indian Bank, BoI, Central BoI, RBL, OneCard and Scapia. Its corpus is mostly UPI apps (GPay, PhonePe, Paytm, CRED, BHIM, Amazon Pay) plus generic bank templates.

### Format families

| Family | Example (masked) | Who handles it |
|---|---|---|
| HDFC UPI sent | `Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 6123XXXXXXXX Not You? Call 1800XXXXXXX/SMS BLOCK UPI to 7308XXXXXX` | PW ✔, KC ✔ |
| HDFC credit card | `Spent Rs.572.25 On HDFC Bank Card 1234 At ..SWIGGY On 2026-11-22:08:26:20.Not You? … SMS BLOCK CC 1234 to 7308XXXXXX` | PW ✔ (CREDIT, merchant), KC ✘ (merchant = phone no.) |
| HDFC NEFT credit | `Update! INR 1.00 deposited in HDFC Bank A/c XX9999 on 30-MAR-26 for NEFT Cr-CITI0100000-ACME TECHNOLOGIES-PERSON NAME-CITINXXXX.Avl bal INR 8.00.` | PW ✔ (merchant = company) |
| HDFC wallet | `Rs.50 Deducted From PayZapp Wallet On 05-11-2026 10:19:24 Bal: Rs.120.00` | PW ✔ |
| SBI UPI | `Dear UPI user A/C X1234 debited by 75.0 on date 12Oct26 trf to ZEPTO MARKETPLA Refno 6123XXXXXXXX If not u? call-1800XXXXXX -SBI` | PW ✔ (ref ✘), KC ✔ (needs_review) |
| SBI debit card | `Dear Customer, transaction number 1234 for Rs.383.00 by SBI Debit Card 0000 done at merchant on 13Sep25 at 21:38:26. Your updated available balance is Rs.XXXX.` | PW ✔ |
| SBI credit card (Unicode-styled!) | `Rs.90.00 𝗌𝗉𝖾𝗇𝗍 𝗈𝗇 𝗒𝗈𝗎𝗋 𝖲𝖡𝖨 𝖢𝗋𝖾𝖽𝗂𝗍 𝖢𝖺𝗋𝖽 𝖾𝗇𝖽𝗂𝗇𝗀 5667 at SUPREMEGOURMET on 13/02/26.` | PW ✔ (needs NFKC normalisation) |
| ICICI UPI | `ICICI Bank Acct XX123 debited for Rs 150.00 on 12-Oct-26; SWIGGY credited. UPI:6123XXXXXXXX. Call 18002662 for dispute.` | PW ✔, KC ✘ (merchant = phone no.) |
| ICICI forex card | `USD 11.80 spent using ICICI Bank Card XX7004 on 03-Sep-25 on 1xJetBrains AI . Avl Limit: INR 17,95,899.53.` | PW ✔ (USD + INR account currency) |
| ICICI autopay notice | `Your account will be debited with Rs 649.00 on 03-Oct-25 towards Netflix … AutoPay MERCHANTMANDATE, RRN 4217XXXXXXXX` | PW → subscription, not txn |
| Axis credit card | `Spent INR 623 using Axis Bank Credit Card no. XX1234 on 24-10-26 17:31:29 IST at SWIGGY FOOD. Avl limit: INR 50376.49.` | PW ✔ (limit separate), KC ✔ (limit→balance ✘) |
| Axis debit | `INR 2000.00 debited from A/c no. XX589034 on AXIS BANK L 04-11-2025 16:06:39 IST. Avl bal: INR 98919.81.` | PW ✔ |
| Kotak UPI | `Sent Rs.15.00 from Kotak Bank AC X1234 to paytmqr2880XXXX@paytm on 14-10-25.UPI Ref 1234XXXXXX.` / `Received Rs.250.00 in your Kotak Bank AC X3333 from john.doe@oksbi …` | PW ✔, KC ✔ |
| PNB | `Ac XX1234 Debited with Rs.5000.00, 20-02-2026 07:47:16. Aval Bal Rs.27000.00 CR. Helpline 1800XXXX-PNB` | PW ✔ (acct ✔), KC ✔ (acct ✘) |
| Bank of Baroda | `Rs.80.00 Dr. from A/c XX123456 on 12-11-2024. AvlBal:Rs1234.56cx. Ref:5221XXXXXXX -Bank of Baroda` | PW ✔ |
| Canara (narration) | `An amount of INR 200.00 has been DEBITED to your account XXX123 on 12/10/2026 towards UPI/6123XXXXXXXX/PAYTM. Total Avail.bal INR 5,000.00` | PW ✘ merchant ("your account XXX123"), KC ✔ |
| IndusInd | `A/c *XX1234 debited by Rs 1234.00 towards xxxx.yyyy@icici. RRN: 5100XXXXXXXX.` | PW ✔ |
| Federal | `Rs 150.00 debited via UPI on 15-08-2024 10:30:25 to VPA john.doe123@okbank.Ref No 9876XXXXXXXX.Small txns?Use UPI Lite!-Federal Bank` | PW ✔ |
| IDFC forex | `Transaction Successful! EUR 500.00 spent on your IDFC FIRST Bank Credit Card ending XX1234 at AMAZON EU on 08-FEB-2025 … Avbl Limit: INR 4074.10` | PW ✔ |
| Yes Bank card-on-UPI | `INR 404.36 spent on YES BANK Card X3349 @UPI_C N S FUEL PORT 24-08-2025 06:17:25 pm. Avl Lmt INR 211,476.24` | PW ✔ |
| Indian Bank | `Rs.2.00 credited to a/c *8175 on 07/10/2025 by a/c linked to VPA someone@axisbank (UPI Ref no 9814XXXXXXXX).Indian Bank` | PW ✔ |
| Central BoI (3-dp!) | `Rs. 5.000 credited to your A/c xxxxxx1234 on 03/01/2026 through NEFT … By.NEXTBILLION TECHNOLOGY PRIVATE LIMI-CBoI` | PW ✔ |
| Amazon Pay (Juspay) | `Payment of Rs 150.50 using Apay Balance successful at merchant. Updated Balance is Rs 850.00 - SMS by Juspay` | PW ✔ |
| GPay / PhonePe push | `Money sent · ₹200 · Swiggy · UPI Ref 9876XXXXXXXX`, `Akash paid you ₹500 via UPI` | KC ✔ |
| UPI Circle / Lite / credit line | `UPI Circle Alert: ₹450.00 debited from A/c XX3412 by delegated user Rohan at Zepto …`, `UPI LITE: ₹120.00 paid to Mother Dairy. Remaining UPI LITE balance: ₹880.00` | KC ✔ |

**Non-transactions both must reject:** OTP (`123456 is OTP for txn of INR 1,500.00 at AMAZON …`), bill-due, collect requests, `will be debited`, recharge confirmations, loan/limit-increase offers, NACH "received for processing", ASBA "blocked".

---

## 4. What to reuse for a Python SMS tracker, and AGPL implications

### 4.1 Recommended shape

This is a hybrid: kharcha's skeleton with PennyWise's knowledge, re-expressed.

1. **Core API (copy kharcha's shape).** `parse(body, sender, ts) -> ParsedTxn | None`, written as pure functions.
   - Amounts as `int` paise; use `Decimal` only at the edges.
   - A `needs_review` flag whenever a fallback path fired.
   - A 16 KB input cap.
   - Return `None` rather than guessing.
2. **Pre-filters in layers (combine both, and fix both).**
   1. Sender gate: drop DLT `-P`/`-G` (PennyWise), drop personal phone-number senders (PennyWise's generic extractor).
   2. Unicode NFKC normalisation, so SBI's styled 𝗌𝗉𝖾𝗇𝗍 becomes "spent". PennyWise handles this per parser; do it once, globally.
   3. A non-transaction regex: start from kharcha's 7 groups and add PennyWise's ASBA, SmartEMI, e-voucher and "due on without a completed verb" rules.
   4. **Scoped failure rule:** reject `failed|declined|unsuccessful` *unless* a reversal/refund credit is present (`reversed|refunded|credited back` + a credit verb). Neither repo does this correctly.
3. **Bank dispatch (PennyWise's idea, kept small).**
   - Normalise the sender: strip the `XX-` circle prefix and the `-S/-T` suffix.
   - Look up a dict of `{"HDFCBK": hdfc, "SBIUPI": sbi, …}` and try bank parsers *before* the generic one.
   - Start with the 6–8 banks you actually receive SMS from.
   - Make each parser **data-driven**: a list of `(template_regex_with_named_groups, type)` entries, not if-ladders. Named groups `amount, merchant, vpa, ref, acct, bal, limit, date` keep every template testable on its own.
4. **Generic fallback (kharcha's chain, plus two fixes).**
   - Strip footers *before* merchant extraction (`Not You?…`, `Call 1800…`, `SMS BLOCK…`, URLs). This fixes kharcha's phone-number merchants.
   - Keep `avl limit` separate from `balance` (PennyWise's `CREDIT_LIMIT_CLAUSE` idea).
5. **Fields neither repo gives you (add them):**
   - a dedicated **`vpa`** field, with the cleaned name kept separately as `merchant`
   - a **`txn_date` parsed from the body**: banks use `13Sep25`, `12-Oct-26`, `2026-11-22:08:26:20`, `20-02-2026 07:47:16`, `06/08/25 17:36`
   - `channel` (UPI / card / NEFT / IMPS / ATM / NACH)
   - `is_card_credit` (PennyWise's CREDIT type matters for net-worth maths)
6. **Dedupe: port kharcha's `decide_capture` almost verbatim** (MIT). The gates are ref → content-hash within ±5 min → amount+direction window requiring evidence.
   - Add PennyWise's soft-delete behaviour: a deleted row's ref still blocks re-import of the *same SMS* via a `(sender, body_sha)` table.
   - SQLite: put a partial `UNIQUE` index on `lower(upi_ref)` where it is not null, plus an index on `(amount_paise, is_income, ts)`.
7. **Categorisation.**
   - Use kharcha's matcher: normalise, word-boundary match, learned rules beat builtin, longest pattern first.
   - Seed it with *your own* keyword table, written fresh.
   - Add a learned `merchant → category` table, written when you re-categorise (PennyWise's idea).
   - Later, a small rule engine (condition → set/tag/block).
8. **Storage.**
   - Keep the **raw SMS** (body, sender, ts) forever, so you can re-parse after parser fixes.
   - Keep an `unrecognized` table for SMS that look money-like but weren't parsed, as a to-do list for new templates.
   - Store a `parser_version` on each row.
9. **Testing.**
   - Use a golden-corpus TSV (sender, body, expected) like PennyWise's `ios-parity.tsv`, built from **your own** inbox and masked.
   - Run differential tests against both repos (my probe harness, below, shows how).
   - Use the `regex` PyPI module rather than `re`. It supports variable-width look-behind, which kharcha's lookaheads and PennyWise's look-behinds port to more easily, and it has timeouts.
10. **Getting SMS into Python:**
    - an "SMS Backup & Restore" XML export
    - `termux-sms-list` (Termux:API)
    - a forwarder app posting to a local endpoint

    The DLT sender ID comes through in all three.

### 4.2 Licensing: AGPL-3.0 (PennyWise) vs MIT (kharcha-core)

*This is not legal advice; it is the usual reading of the licences.*

- **Porting PennyWise code to Python is still a derivative work.** A translation counts as "based on" the original, so copyright follows the expression: the regexes, the template ladders, the keyword tables in `SharedCategoryMapping.kt`, and the curated test corpus.
- **If you ever *convey* such a derivative** (publish it, ship an app, hand a binary to someone), the whole program must be AGPL-3.0 with source available.
- **AGPL §13 (network use):** if other people use your modified program over a network, for example a hosted dashboard or an API that ingests their SMS, you must offer them the source. That applies even if you never distribute files.
- **Pure private use triggers nothing.** Running a derivative only for yourself, never conveyed and never served to others, carries no AGPL obligations. The risk comes later if the project grows into something shared.
- **Not covered by copyright, so free to use:**
  - facts and ideas, such as which sender IDs a bank uses ("HDFCBK"), the fact that HDFC credit-card SMS carry `BLOCK CC`, and that ICICI puts the limit after "Avl Limit"
  - algorithms, such as "try ref, then content hash, then a time window", or "mask the credit-limit clause before reading the amount"
  - the bank-authored SMS template wording itself (short and functional)

  Learning from PennyWise and **writing your own patterns from your own SMS samples** is the clean path. If you want to be strict, keep the person who reads PennyWise separate from the person who writes the code.
- **Test data:** PennyWise's test SMS and `ios-parity.tsv` are distributed under AGPL as part of the repo. Copying them into your repo as fixtures risks pulling the AGPL in. Use them only as an *external* oracle (read at test time from the clone in `./research/`, never vendored), or build your own corpus.
- **Trademark:** never use the "PennyWise" name or logo (`TRADEMARKS.md`).
- **kharcha-core is MIT:** copy or port anything, including the regexes, `decide_capture`, `categorize`, `money` and the corpus. Keep the MIT copyright notice in your source, for example a `THIRD_PARTY_LICENSES` file plus a header in the ported module.
- **Combining:** MIT code is compatible with whatever licence you choose. Mixing in PennyWise-derived code forces AGPL on the whole program, so keep PennyWise-inspired logic as clean-room work.

---

## 5. Probe: same 16 SMS through both engines

To compare the two on equal input, I wrote 16 realistic Indian SMS: 10 UPI, card and failure cases, plus promo, OTP, reversal, Lite and autopay. I ran them through `BankParserFactory.parse` (PennyWise) and `engine::parse` (kharcha). The harnesses live in scratch copies only.

| Probe | PennyWise | kharcha-core | Correct |
|---|---|---|---|
| SBI "debited … Transaction failed. Amount will be reversed" | **EXPENSE ₹500** ✘ | None ✔ | None |
| Axis "UPI transaction of Rs 500 … failed" | **EXPENSE ₹500** ✘ | None ✔ | None |
| HDFC UPI sent | ₹250 SWIGGY ref ✔ | ₹250 SWIGGY ref ✔ | |
| Same + "-HDFC Bank" footer | **different txn id** (body hash) | **same hash** ✔ | same |
| ICICI UPI | SWIGGY ✔ | merchant **"9215676766"** ✘ | SWIGGY |
| SBI UPI (`Refno`) | merchant ✔, **ref missed** | ✔ (needs_review) | |
| Kotak credit from `98…@ybl` | INCOME, merchant = mobile | INCOME, merchant = mobile | (VPA field needed) |
| Canara `UPI/<ref>/PAYTM` | merchant **"your account XXX123"**, ref missed ✘ | PAYTM, ref, bal ✔ | |
| HDFC "Get cashback of Rs.100 on your next payment…" | None ✔ | **OUT ₹100** ✘ | None |
| HDFC OTP with amount | None ✔ | None ✔ | None |
| HDFC credit-card spend | CREDIT, SWIGGY, card ✔ | merchant **"7308080808"** ✘ | |
| Axis credit-card spend | CREDIT, limit=50376.49 ✔ | **balance**=50376.49 ✘ | limit |
| PNB debit | acct 1234, bal ✔ | acct **missed** | |
| HDFC reversal of failed UPI (money in) | INCOME ₹250 ✔ (merchant junk) | **None** ✘ | INCOME |
| UPI Lite top-up | EXPENSE ₹1000 (debatable) | None (debatable) | transfer to self |
| "Rs.649 will be debited … AutoPay" | None ✔ | None ✔ | None |

**Score on clear-cut rows:**
- PennyWise is wrong on 4: two failed-UPI false spends, the Canara merchant, and the HDFC footer dedupe.
- kharcha is wrong on 6: three wrong merchants, the promo spend, the limit treated as balance, and the dropped reversal.
- PennyWise wins on bank-specific fields; kharcha wins on dedupe and narration parsing.

The probe inputs are not in the repo. To reproduce, append Kotlin/Rust harnesses that call the two entry points above.

---

## Top 5 findings

1. **Neither repo handles failed transactions correctly, and this is the biggest correctness risk.**
   - PennyWise's Indian base class has no generic failure check, so "debited … transaction failed" and "UPI … failed" are booked as spends.
   - kharcha drops anything containing "failed", including the **refund credit** for a failed payment.
   - Your tracker needs a scoped rule: failure means reject, unless a reversal/refund credit is present.
2. **Use kharcha's dedupe, not PennyWise's.**
   - kharcha: UPI ref → content hash over amount|direction|merchant|ref (no sender, no body) inside ±5 min → amount window with evidence. It is footer-proof, works across SMS and push, and is MIT.
   - PennyWise: `md5(body)` breaks on a single changed footer and needed four app-level patch layers.
3. **The value in PennyWise is its knowledge of bank formats, not its code, and the AGPL makes that distinction matter.**
   - 58 Indian issuers, 2.4k tests and 276 INR golden rows encode real template quirks: `BLOCK CC` means a credit card, the credit-limit clause has to be masked before reading the amount, there are forex card spends, Unicode-styled SBI text, and 3-decimal CBoI amounts.
   - Learn the facts, re-implement them clean-room in data-driven per-bank templates, and use PennyWise only as an external test oracle. Porting its regexes or tables makes your tracker AGPL as soon as it's shared or served over a network.
4. **Both repos lack fields you asked for.**
   - Neither stores the **VPA** separately (both fold it into the merchant name or discard it).
   - Neither parses the **transaction date from the body** (both trust the SMS timestamp).
   - kharcha conflates **available credit limit** with balance.
   - Design these fields in from day one: `vpa`, `txn_date`, `channel`, `limit`, `is_card_credit`, and keep the raw SMS for re-parsing.
5. **Maturity is lopsided, and the best design combines them.**
   - PennyWise is mature but accreted: 179 order-sensitive parsers, if-ladders, inconsistent shared safety checks.
   - kharcha is clean but v0.1 and generic-only: one commit, docs drifting from code, footer phone numbers leaking into merchants, an over-broad keyword filter.
   - For Python: kharcha's skeleton (pure `parse()`, paise, `needs_review`, `decide_capture`, learned-beats-builtin categoriser), with footer stripping, NFKC normalisation and a sender-dispatched set of 6–8 data-driven bank templates for the banks you actually use.
