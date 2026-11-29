# koin_engine

Koin's SMS engine. It turns Indian bank SMS into **transactions**, **bill reminders** and **balance snapshots**.
It's pure Dart, with no Flutter, no database and no I/O, so it's easy to test and update on its own.

It's a port of the Python engine (`engine/koin` on branch `koin-parser-engine`), which stays the reference
implementation. **Status:** models and API defined (step 1); the logic is being ported (see `plans/engine/`).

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

// category: user rules > learned payee map > keywords > defaults
final cat = engine.categorize(t, learned: {'swiggy': 'Food & Drinks'});
```

## Rules
- **Money is `Money(minor, currency)`**: integer paise, never `double`.
- **Models are immutable.** Changes go through `copyWith`.
- **JSON keys mirror the Python engine's output**, so golden files compare 1:1.
- **Only `package:koin_engine/koin_engine.dart` is public.** Don't import `src/` from the app.

## Updating the engine
1. Change the Python reference engine and its tests. Re-export the golden files
   (`tools/export_golden.py` → `test/golden/`).
2. Port the change here. `dart test` must pass: Dart output must equal Python output on every golden row.
3. The app only needs changes if the public API changed.

## Develop
```bash
cd packages/koin_engine
dart pub get
dart analyze      # 0 issues
dart test
```
