# MoneyPrism parser module — findings & comparison to Koin

Source: https://github.com/qtw4c7phzx-alt/Moneyprism (cloned and read on 2026-10-12).
MoneyPrism is an unrelated Flutter app solving the same problem as Koin's SMS
engine (Indian bank/UPI/wallet SMS → structured transactions). Notes below are
for pulling good ideas into `lib/services/sms_engine/`, not a literal
dependency.

## Architecture

Pluggable, country-based parser registry — one interface instead of a static class:

```
SMS text + sender
      │
      ▼
ParserRegistry.parse()  ── tries each registered CountryParser in order
      │
      ▼
IndiaParser.canParse()  ── cheap gate: does the SMS mention Rs/INR/₹/rupee?
      │ (if yes)
      ▼
IndiaParser.parse()     ── extraction pipeline
      │
      ▼
ParsedTransaction       ── rich typed result, or null
```

- `CountryParser` (`lib/core/parser/base_parser.dart`): `countryCode`, `canParse(sms, sender)`, `parse(sms, sender)`.
- `ParserRegistry` holds `List<CountryParser>`, returns first match. Today just `[IndiaParser()]`.
- Explicitly designed so a new country = one new class + one line in the registry list. No other files touched.
- Cleaner shape than Koin's current `SmsParser` static class — "a registry of country parsers" vs. "a function that only ever handled India."

## Parsing pipeline (`india_parser.dart`)

1. **Normalize once, up front**: lowercase, fold `₹`/`INR` both down to a single `rs.` token, strip thousands-commas, collapse whitespace. Every downstream regex only needs to know about `rs.`. Koin's parser instead carries `Rs`/`INR`/`₹` as alternation in every regex — normalizing first is simpler and less error-prone.
2. **Type detection**: debit/credit keyword lists, same substring-check approach as Koin, but broader (`'atm'`, `'pos'`, `'charged'`, `'deducted'` on the debit side — not in Koin's list).
3. **Early reject**: if type is `unknown` AND no `rs<digits>` pattern anywhere → `return null`.
4. **Extract independently**: amount, balance, *separately* outstanding balance for credit cards, account number (normalized to `XX1234`), reference number, date (3 formats tried in order), UPI handle.
5. **Account type classification**: `bank` / `card` / `wallet` / `upi` / `unknown` — a transaction can be a **card** transaction with a **scheme** (Visa/Mastercard/RuPay/Amex/Diners) and **type** (credit/debit card). Koin's model has no card concept at all — bank account transactions only.
6. **Bank name**: sender ID checked first via a `senderID → bank name` map (DLT headers like `HDFCBK`), falls back to body keyword search. Same two-tier strategy as Koin's `BankDirectory`, but pure data (no logos/colors mixed into the parsing-layer model).
7. **Merchant extraction**: single regex `(?:at|to|towards|merchant[:\s]+)\s*(...)`. Simpler than Koin's 7-pattern cascade — doesn't have Koin's "grabs boilerplate as merchant name" bug class, but also less capable (no VPA-priority pattern, no common-merchant whitelist).
8. **Category detection**: ordered `(keywords, category)` list, 19 categories. Far more exhaustive than Koin's keyword list pre-tuning (includes Blinkit/Zepto/Meesho — the exact gaps found tuning Koin against real data). Explicitly orders `salary` and `emi` checks *before* the generic `transfer` bucket to avoid misclassification — Koin doesn't guard against this ordering issue.
9. **Final validity check**: reject only if `amount == null && refNo == null` — slightly looser than Koin (which requires amount specifically).
10. **Dedup ID**: `sha256(rawSms.trim()).substring(0, 16)` as the transaction's primary key.

## Data model (`parsed_transaction.dart`, `enums.dart`)

Richer typed model than Koin's `TransactionModel`:
- `TransactionType` (credit/debit/unknown) — same as Koin.
- `AccountType` (bank/card/wallet/upi/unknown) — Koin has no equivalent.
- `CardType` (credit/debit) + `CardScheme` (visa/mastercard/rupay/maestro/amex/diners) — Koin has nothing for cards.
- `WalletProvider` enum (14 providers) — Koin only has wallet names as free-text category keywords, not a typed field.
- `TransactionCategory` enum (19 values) vs. Koin's untyped `String? category`.

## Storage / dedup (`transaction_dao.dart`)

sqflite with `ConflictAlgorithm.ignore` against the SHA-256 `id` as primary key — same pattern Koin now uses (`dedup_key` column + `ConflictAlgorithm.ignore`, added in the sqflite migration).

**Key difference, worth remembering:**
- MoneyPrism dedups on **hash of the entire raw SMS text**. Simple, but fragile to the same logical transaction arriving as two slightly different SMS strings (e.g. re-delivery with a trailing space / appended timestamp) — would be treated as two transactions.
- Koin dedups on a **composite key**: sender + amount + reference number + minute-rounded timestamp. More robust to exact-text variance, but computed from more volatile fields (if any of those four differ even slightly, dedup fails to catch it).
- Neither is strictly better — worth a deliberate choice later rather than leaving it as an accident of migration order.

## Minor note (not a blocker)

`kUpiHandleMap` in `upi_handles.dart` defines `'@oksbi'` twice (once under SBI, once under a "PhonePe" comment block) — both map to the same display string, so it's dead duplication, not a functional bug.

## Ideas worth pulling into Koin's engine

- [ ] Normalize currency symbols (`₹`/`INR` → `Rs.`) once up front instead of carrying 3-way alternation through every regex.
- [ ] Add `salary`/`emi` category checks *before* the generic `transfer` bucket (ordering fix, cheap).
- [ ] Consider an `AccountType`/card-scheme model if Koin ever needs to distinguish card transactions from bank-account transactions.
- [ ] Consider adopting the `CountryParser`/registry shape if Koin ever needs non-Indian bank support — currently no pressure to do this, just noting the pattern.
- [ ] Decide deliberately between SMS-hash dedup vs. composite-key dedup rather than treating it as settled.
