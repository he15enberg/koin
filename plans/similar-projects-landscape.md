# Landscape: similar SMS/transaction-parsing projects & APIs

Web research conducted 2026-10-12. Scope: mid-scale open-source apps, parser
libraries, and proprietary/closed APIs solving the same problem as Koin's
`services/sms_engine/` — turning bank/UPI/wallet SMS (or, in some markets,
notifications) into structured transaction data.

## Open-source apps (Android/Flutter, SMS → transactions)

| Project | Stack | Parsing approach | Notable detail |
|---|---|---|---|
| [PennyWise AI](https://github.com/sarim2000/pennywiseai-tracker) | Kotlin, Android | Regex extraction; on-device LLM (Qwen 2.5 → Gemma 3 1B) used only for an optional chat feature, never extraction | 520+ GitHub stars, actively maintained into 2026, expanding to Sri Lanka/Bangladesh banks. AGPL-3.0 (license label inconsistent across mirrors — verify against repo LICENSE file). |
| [Cashiro](https://f-droid.org/packages/com.ritesh.cashiro/) | Android | Regex + **PDF bank-statement parsing** as a second ingestion path | GPL-3.0, F-Droid distributed, author Ritesh Kanwar |
| [money-made-sms-expense-tracker](https://github.com/Faydevlop/money-made-sms-expense-tracker) | React Native | Regex, local SQLite only | Release build doesn't request INTERNET permission at all — stronger privacy posture than Koin currently claims |
| [Kanri](https://github.com/omkarnub/Kanri) | Android | SMS **+ payment-app notifications** (dual source) | SQLCipher AES-256 at rest — solves the encryption-at-rest gap flagged for Koin |
| [MoneyPrism](https://github.com/qtw4c7phzx-alt/Moneyprism) | Flutter | Regex, pluggable `CountryParser` registry | Full write-up in `plans/moneyprism-parser-notes.md` |
| `nishanthdn96/expense-tracker`, `wealth-wave/Auto-Expense-Tracker`, `akash6619/spendtracker`, `abhishekpeddada/expense_tracker` | Mixed (Android/Kotlin, Flutter) | Regex | Smaller, less mature — same overall pattern, not individually differentiated |

**Bluecoins** (closed-source, well-documented via vendor help pages): when an SMS
has multiple numbers and the parser can't tell which is the amount, it lets the
user disambiguate once and **remembers that choice per sender** from then on.
None of the open-source projects (including Koin) implement this — cheap,
high-value idea worth stealing. Bluecoins also combines SMS reading with
Android's `NotificationListenerService` against an explicit per-app allowlist
of banking apps (not blanket notification access).

## Open-source parser libraries (engine only, not a full app)

- [`transaction_sms_parser`](https://pub.dev/packages/transaction_sms_parser) (Dart) — 30+ Indian banks, card + wallet detection
- [`upi_sms_parser`](https://pub.dev/packages/upi_sms_parser) (Dart) — UPI-specific, returns null for non-transaction SMS (same null-contract as Koin's `SmsParser`)
- [`bank_upi_sms_parser`](https://pub.dev/packages/bank_upi_sms_parser) (Dart) — narrow, PNB + ICICI only
- [`transaction-sms-parser`](https://github.com/saurabhgupta050890/transaction-sms-parser) — bank/card/wallet structured extraction
- [`momo_sms`](https://pub.dev/packages/momo_sms) (Dart, MIT) — East Africa mobile money (M-Pesa, Airtel Money, Tigo Pesa, HaloPesa); explicitly designed to keep capturing transactions when the app is killed/backgrounded
- `sms-parser` / `sms-transaction-parser` (npm) — early-stage, Nigeria-focused
- `credit-card-sms-parser` (RubyGem) — Korean card issuers only
- [MomoParse](https://pypi.org/project/momoparse/) (Python) — Ghana/West Africa MoMo SMS → JSON; pitches itself as "Plaid Enrich for mobile money"
- Hover SDK — dashboard for writing regex parsers with named capture groups for mobile-money SMS (Africa-focused infra product)

## Proprietary / closed B2B APIs

- **[FinArt](https://finart.app/business.html)** — SMS-parsing-as-a-service for India/Sri Lanka/GCC. Converts bank/card/wallet alerts to structured JSON and adds derived signals (estimated monthly income, loan intent). Directly monetizes what Koin's engine produces internally, plus credit-scoring inference on top.
- **Perfios** (acquired Karza, Feb 2022) — enterprise bank-statement/SMS analysis for lending/underwriting; no public pricing or self-serve sandbox.
- **Setu** (Pine Labs-owned) — spans Account Aggregator TSP, payments, and identity verification product lines.
- **Zafin Transaction Enrichment API** — categorization/merchant-enrichment aimed at banks' own raw feeds, not SMS-specific, enterprise-targeted.
- **Yodlee, Plaid, Tink, TrueLayer, MX, Finicity** — developed-market answer to the same problem via real open-banking APIs (PSD2 in UK/EU, direct bank APIs in US). They don't parse SMS at all — SMS scraping is fundamentally a workaround for markets without bank API access.

## The architecture that actually matters: India's Account Aggregator (AA) framework

RBI-regulated, consent-based data-sharing system, live since September 2021,
reportedly 2.6B+ linked accounts as of late 2025 (vendor-reported figure, not
independently verified here). A licensed NBFC ("Account Aggregator") moves
financial data from the holding institution to the requesting app with
explicit, purpose-limited, revocable user consent — and is barred from reading
or storing the data itself.

**Honest trade-off** (per multiple lending-industry sources): even
sophisticated fintech lenders don't treat AA as a full replacement for
statement/SMS parsing — they run both, because AA only covers banks that have
onboarded to the framework, while SMS/statement parsing works regardless of
bank participation.

**What this would mean for Koin**: AA would replace the entire SMS-regex
pipeline with a one-time user consent + direct data pull from the bank —
eliminating the parsing-accuracy problem entirely, at the cost of requiring
the user's bank to support AA and a real backend acting as a Financial
Information User (FIU). Not a drop-in change; a genuine architecture decision,
not a tuning pass.

## Cross-cutting patterns across every system surveyed

1. **Every serious open-source project uses regex for the actual extraction
   step, not ML/LLM** — PennyWise and Cashiro both market "AI" prominently but
   confirmed (via their own docs) that it's a bolt-on chat feature, never the
   parser. Validates the "tune regex against real data" approach taken for
   Koin's engine rather than jumping to NER/LLM extraction.
2. **Encryption-at-rest and local-only storage are table stakes** for
   privacy-positioned competitors (Kanri's SQLCipher, money-made's
   no-INTERNET-permission build). Sharpest concrete gap vs. Koin today — see
   the Isar-vs-sqflite discussion; sqflite migration didn't add encryption.
3. **Notification-listening is a real, actively-used supplement to SMS**, not
   just theoretical — Bluecoins and Kanri both combine it with SMS reading
   against an explicit per-app allowlist, not blanket notification access.
4. **Every source independently confirms bank SMS rarely includes a merchant
   category** — category classification will always be a heuristic/guesswork
   layer bolted on top of extraction, in every system surveyed, not a
   Koin-specific limitation.

## Open questions / not resolved by this research

- Found no technical detail on Walnut's (the pioneering Indian SMS-expense
  app, later associated with PhonePe) actual server-side architecture or
  parsing pipeline — only user-facing behavior from press coverage.
- No Nigerian-specific parsing tools found (OPay, PalmPay, bank USSD alerts) —
  would need a dedicated follow-up search.
- Finbit.io, referenced in earlier conversation, returned no search results —
  unclear if it's a real/current product under that name.
