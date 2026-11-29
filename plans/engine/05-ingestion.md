# Step 5: ingestion layer (SMS → engine → DB)

> **As built:** `lib/ingestion/` = `sms_source.dart` (`SmsSource` + `TelephonySmsSource`), `sms_ingestor.dart`
> (filter → skip known → pair live/inbox echoes → parse on an isolate → reconcile vs last 7 days → categorise →
> one DB transaction), `background_sms_handler.dart`, `ingestion_service.dart` (import, catch-up, live).
> Plugin: **`another_telephony`** (MIT). `easy_sms_receiver` (GPL-3.0) and `flutter_background_service` go in step 6.
> **No foreground service:** the SMS_RECEIVED broadcast wakes a headless Dart handler even when the app is closed,
> so there's no persistent notification and no Android 14/15 `dataSync` limits. Catch-up on app open covers anything missed.
> Non-bank SMS are never stored. Verified locally: real inbox 6,386 SMS → 4,860 transactions, 743 duplicates,
> identical ids/amounts/types/categories to the Python engine; a re-scan adds nothing.

One module owns everything about getting SMS into the database. It's the only code that calls `koin_engine`.

## Layout
```
lib/ingestion/
├── sms_source.dart          interface: inbox(since), incoming stream (one plugin behind it)
├── importer.dart            first-run and re-scan import (background isolate, progress stream)
├── live_ingestor.dart       foreground: new SMS → parse → reconcile → save
├── background_service.dart  Android foreground service (works when the app is closed)
└── ingestion_service.dart   GetX service: start/stop, status, wires the above together
```

## SMS plugins
Keep **one** plugin for both inbox reading and live receive, evaluated in this order: `another_telephony` (inbox
+ incoming + background handler) → fallback `flutter_sms_inbox` + `easy_sms_receiver`. Remove the unused one(s).
The rest of the app only sees `SmsSource`.

## Flows

**First-run import / re-scan**
1. Read the inbox (bank-like senders only: DLT pattern `XX-XXXXXX-[STPG]` or a known bank code; skip personal numbers)
2. In a background isolate (`Isolate.run`): `engine.parse()` each SMS, then `engine.reconcile()` on the batch
3. Write in one drift transaction: `sms_log` (all), `transactions` (kept), `bills`, `balance_snapshots`,
   upsert `accounts`
4. Report progress (`processed / total`, current phase) as a stream for the SMS loader screen
5. Re-scan keeps user data: `category_user`, notes, tags and excluded are preserved by `txn_id`

**Live SMS (app open)**
1. Incoming SMS → skip if its `sms_key` is already in `sms_log` (no double processing)
2. `parse()` → if a transaction: `reconcile(new, existing: last 7 days)`, then insert or mark duplicate
3. Update the account balance; store a bill if present
4. The repositories' streams update the UI automatically

**Background (app closed)**
- `flutter_background_service` as an Android foreground service with `foregroundServiceType="dataSync"`
  (Android 14+), started after onboarding, restarted on boot, with a low-priority persistent notification
- Same code path as live (shared DB through drift isolates)
- Later: a location lookup at SMS time (permission option B), when the location feature lands

## Reliability
- Idempotent: `sms_key` PK + `txn_id` PK, so re-processing never duplicates
- Single listener (fixes today's "listener already active" double start)
- Errors are logged with `AppLogger`; the SMS is kept in `sms_log` with status `error` and retried on next import
- "Report missed SMS" = list `sms_log` rows with status `rejected` / `error` for the user to flag

## Done when
- on the phone: a fresh install imports your real SMS, and the counts match the Python engine
  (6,386 SMS → 4,860 transactions, same duplicates and categories). The comparison runs locally; data is never committed
- a new SMS while the app is open appears within ~1 s; with the app closed it's there on next open
- killing the app or rebooting doesn't lose or duplicate transactions
