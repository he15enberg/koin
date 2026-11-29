# PennyWise AI parser engine — findings & comparison to Koin

Source: https://github.com/sarim2000/pennywiseai-tracker (cloned and read on
2026-10-12). By far the most mature implementation surveyed in this
conversation — a dedicated `parser-core` Kotlin Multiplatform module, ~170
individual bank parser classes across 20+ countries, ~150 dedicated test
files (near 1:1 with parsers), 29,427 lines just in `bank/*.kt`. Comments
throughout reference specific resolved GitHub issues (#698, #762, #885, #886,
#888, #894) — this has been hardened against real production traffic over
time, not written once and left alone.

## Architecture

```
SMS (body, sender, timestamp)
      │
      ▼
BankParserFactory.getParsers(sender)   ── ALL parsers whose canHandle(sender) matches
      │
      ▼
firstNotNullOfOrNull { it.parse(...) } ── tries each in order, first non-null wins
      │
      ▼
ParsedTransaction  (or null)
```

One abstract `BankParser`, one concrete subclass per bank (`HDFCBankParser`,
`SBIBankParser`, `MPESAParser`, ... ~170 total). `BankParserFactory` holds a
flat ordered list with extensive comments explaining *why* the order matters
— multiple banks legitimately share sender IDs (M-Pesa across
Kenya/Tanzania/Mozambique is the recurring example). `getParsers(sender)`
returns every matching parser; `parse()` tries each in turn
(`firstNotNullOfOrNull`) until one returns non-null — each parser gates its
own `parse()` on message *content*, so the wrong-country parser for a shared
sender just returns null and the next gets a turn.

**Koin has no equivalent.** `BankDirectory` is a flat substring match against
one list — no mechanism for "try multiple candidates, let content decide."

## Base `BankParser.parse()` pipeline

Template method: `isTransactionMessage()` → `extractAmount()` →
`extractTransactionType()` → (if CREDIT) `extractAvailableLimit()` →
`extractAccountLast4()` → build `ParsedTransaction`. Every step is `open`;
subclasses override only what they need.

Three things here are better than anything else surveyed, including Koin's
post-tuning engine:

1. **Credit-limit masking before amount extraction.** `CREDIT_LIMIT_CLAUSE`
   regex strips `"Avl Limit: INR 57888.3"`-style clauses out of the message
   *before* amount patterns run — otherwise a naive first-match regex grabs
   the credit limit instead of the real transaction amount. **Koin has no
   guard against this — worth checking if it's a live bug.**
2. **`isNonTransactionMessage()` is the richest "is this real" filter
   surveyed.** Beyond OTP/promo/pending-request (which Koin now has after
   this session's tuning), it separately guards:
   - ASBA/IPO fund-blocking ("money is earmarked, not debited")
   - reward-voucher *delivery* notices (careful not to suppress an actual
     voucher purchase — checks for absence of spent/debited/charged)
   - "convert your bill to EMI" marketing offers, while still letting a real
     completed EMI conversion through (presence of a debit verb)
   - future auto-debit intimations ("will be auto-debited")
   - bill-due reminders, with an explicit carve-out: a real payment that
     happens to mention a due date ("Sent Rs.X … for EMI due on …") isn't
     swept up, by checking for a completed-money verb co-occurring
3. **Account-last-4 validated against date/year false positives.**
   `isValidAccountLast4()` checks whether the captured 4 digits are actually
   part of a `dd/mm/yyyy` date or a bare year (2000–2099) nearby, with a
   contextual exception if "Account"/"A/c" precedes it within 25 chars.
   **Neither Koin nor MoneyPrism guard against this** — a transaction dated
   `04/11/2025` could have "2025" misread as an account number.

## Per-bank depth (`HDFCBankParser`, 735 lines, as the example)

~10 distinct ordered merchant-extraction branches (reversal/refund format,
card-at-merchant, ATM-with-location, NEFT/RTGS credit, salary deposit,
VPA-with-name, VPA-only, mandate "towards X", "For: X" alerts...).
Transaction-type classification has HDFC-specific ordering fixes — e.g.
reversals classified as INCOME *before* generic debit keywords, because a
credit-card reversal paying down an outstanding balance has income semantics
even though the narration contains "paid." E-Mandate/subscription parsing is
a separate concern from regular transactions.

**Takeaway:** a flat country-wide parser (what Koin and MoneyPrism both do)
has a ceiling — HDFC alone has enough real-world template variation to
justify its own 735-line class once you're dealing with production traffic
at scale.

## Categorization is deliberately NOT in the parser

`ParsedTransaction` has no `category` field at all. Categorization is a
separate, **user-configurable rule engine** (`RuleEngine.kt`) operating on
the already-parsed transaction:
- Rules have ordered conditions (field/operator/value, chained AND/OR;
  operators include `CONTAINS`, `REGEX_MATCHES`, numeric comparisons,
  `IS_EMPTY`)
- Actions: `SET`/`CLEAR`/`APPEND`/`PREPEND` on category/merchant/narration/
  type, `ADD_TAG`/`REMOVE_TAG`, and a `BLOCK` action that suppresses a
  transaction entirely
- Fields evaluable: amount, type, category, merchant, narration, raw SMS
  text, bank name, transaction hour/time/day-of-week/day-of-month/date,
  account (bank+last4 composite)

This is architecturally the most flexible categorization approach surveyed —
closer to Gmail filters / IFTTT than a hardcoded keyword map. A user can fix
a miscategorized merchant themselves without an app update. Neither Koin nor
MoneyPrism support this; both bake category into parse-time keyword
matching.

## Deduplication — far richer than anything else surveyed, including Koin's

Parser-level ID: `md5("$sender|$normalizedAmount|$smsBodyHash")`. **Timestamp
deliberately excluded** — comment explains Android's BroadcastReceiver and
ContentProvider APIs report *different* timestamps for the same SMS, so
including it would break dedup. (Koin's current dedup key rounds timestamp to
the minute as a mitigation — PennyWise's finding suggests that may not always
be enough; dropping timestamp from the key entirely and relying on body-hash
is the more robust fix.)

The real sophistication is at the app layer, in `TransactionDeduplication.kt`:

- **Cross-channel dedup** (SMS vs. push notification): the same charge can
  arrive via both channels with completely different sender IDs and body
  text (hashes never match). Matched instead on bank + currency + merchant
  name + account, checked inside the same lock as the insert to close the
  race window where both arrive near-simultaneously.
- **UPI reference fuzzy-matching with a 24-hour window**: handles carrier
  delays causing the same UPI transaction to show up via multiple SMS with
  different timestamps. Matched on reference + type + currency + amount +
  account.
- **Self-healing against known parser bugs** (`isParseArtifact()`):
  recognizes when an already-stored transaction was saved with a value a
  *known, now-fixed* bug would have produced (dropped decimals: "11348.7"
  stored as "11348"; credit-limit-stored-as-amount) and allows correcting it
  in place from a fresh parse of the same SMS — dedup doing double duty as
  bug-fix propagation to historical data, rather than leaving bad data stuck
  forever. **Genuinely novel — nothing else surveyed does this.**
- **Quality-based duplicate resolution**: when multiple duplicate rows exist
  in a cluster, a comparator picks the "best" one to keep (prefers an
  SBI-sourced copy, then presence of `balanceAfter`, then earliest date).

## Testing

~150 dedicated test files, essentially 1:1 with parser classes
(`TestHDFCBankParser.kt`, `TestMPESAParser.kt`, etc.) plus cross-cutting
tests (`SmsReportRegressionTest.kt`, `BankSamplesDocTest.kt`,
`SupportedBanksDocTest.kt`). Far beyond Koin's current test coverage (which,
as of this session, is the Python mirror's 35 tests — the Dart engine itself
has zero automated tests).

## Ideas worth pulling into Koin's engine

- [ ] Mask "Avl/Available Credit Limit" clauses out of the message before
      running amount-extraction regexes (cheap, directly prevents a known bug
      class).
- [ ] Guard account-last-4 extraction against matching part of a date or a
      bare year — check surrounding context before accepting the digits.
- [ ] Consider separating categorization from parsing entirely — even a
      simple ordered condition/action list (not necessarily user-editable at
      first) would be a meaningfully more extensible shape than a hardcoded
      keyword dictionary.
- [ ] Reconsider dedup key: drop timestamp entirely (rely on sender + amount
      + SMS-body-hash) rather than minute-rounding, per PennyWise's
      documented reason for excluding it.
- [ ] If Koin ever adds a notification-listener fallback (see
      `plans/similar-projects-landscape.md`), the cross-channel same-charge
      dedup logic here is the reference implementation to study.
- [ ] Expand `isNonTransactionMessage`-equivalent guards: ASBA/IPO
      fund-blocking, reward-voucher delivery notices, bill-due reminders with
      a completed-money-verb carve-out.
