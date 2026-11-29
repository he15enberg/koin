# koin_engine

Koin's SMS engine. It turns Indian bank SMS into **transactions**, **bill reminders** and **balance snapshots**.
It's pure Dart, with no Flutter, no database and no I/O, so it's easy to test and update on its own.

It's a port of the Python engine (`engine/koin` on branch `koin-parser-engine`), which stays the reference
implementation. **Status:** fully ported. On every golden fixture the Dart output equals the Python output:

| Fixture | Cases |
|---|---|
| parse (unit, external, synthetic) | 1,371 SMS |
| bills / payee / categorize / reconcile | 53 / 235 / 789 / 14 |
| text helpers (normalise, dates, money, sender ids) | 3,158 |

Speed: well under 1 ms per SMS on a desktop VM (benchmark test). All times are treated as **IST** (UTC+5:30),
the same as the Python engine, so results never depend on the device timezone.

## API

```dart
import 'package:koin_engine/koin_engine.dart';

final engine = KoinEngine();

// one SMS
final r = engine.parse(Sms(body: body, sender: 'VM-HDFCBK-S', timestampMs: ts));
if (r.isTransaction) {
  final t = r.transaction!;      // direction, type, amount (Money, paise), payee, account, ref, balance, category…
} else {
  r.rejection!.reason;           // otp, promo, failed, futureDebit, reminderDue, …
  r.bill;                        // set for bill / due reminders
  r.balance;                     // set for balance-only SMS
}

// a batch: dedupe (double SMS, same ref, card-payment pairs), bank fix for UPI-app SMS, self-transfers
final rec = engine.reconcile(newTxns, existing: last7Days, ownNames: {'MY NAME'});

// category: user rules > learned payee map > keywords > defaults (call after reconcile)
final cat = engine.categorize(t, learned: {'swiggy': 'Food & Drinks'});

// stable id of an SMS (equals the txnId of the transaction it produces)
final key = smsKey(sms);
```

## Rules
- **Money is `Money(minor, currency)`**: integer paise, never `double`.
- **Models are immutable.** Changes go through `copyWith`.
- **JSON keys mirror the Python engine's output**, so golden files compare 1:1.
- **Only `package:koin_engine/koin_engine.dart` is public.** Don't import `src/` from the app.

## Updating the engine
1. Change the Python reference engine and its tests. Re-export the golden files and the generated data
   (`tools/export_golden.py` → `test/golden/`, `tools/export_dart_data.py` → `keywords.g.dart`, `unicode_digits.g.dart`).
2. Port the change here. `dart test` must pass: Dart output must equal Python output on every golden row.
3. Bump `koinEngineVersion` when parsing output can change: the app then re-parses stored SMS once
   (engine fields refresh, user edits are kept).
4. The app only needs changes if the public API changed.

## Layout
```
lib/src/models/      public data types (Money, KoinTransaction, Bill, BalanceSnapshot, results, enums)
lib/src/text/        Python-compatible helpers, normalise, dates, exact decimals
lib/src/banks/       bank registry + exact templates (HDFC, IOB, BoB, SBI) + 23 more banks by sender
lib/src/parse/       filters, generic extractor, payee names, bills
lib/src/categorize/  keyword index + categoriser
lib/src/batch/       dedupe, self-transfers, account-bank fix, balance snapshots
lib/src/data/        keywords.g.dart (generated)
```

## Develop
```bash
cd packages/koin_engine
dart pub get
dart analyze      # 0 issues
dart test
```
