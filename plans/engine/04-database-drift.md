# Step 4: storage on SQLite + drift + SQLCipher

Replace the sqflite `koin.db` (2 tables, hand-written SQL, `double` money) with a typed, encrypted drift
database that streams changes to the UI.

## Packages
`drift`, `drift_flutter`, `sqlite3`, `flutter_secure_storage` (DB key in the Android Keystore); dev: `drift_dev`,
`build_runner`. Remove `sqflite` in step 6.

**Encryption (as built):** `sqlcipher_flutter_libs` is end-of-life. `package:sqlite3` 3.x bundles SQLite through
build hooks, and `hooks: user_defines: sqlite3: source: sqlite3mc` in `pubspec.yaml` selects
**SQLite3MultipleCiphers**. The key is applied with `PRAGMA hexkey` in the connection `setup`
(`KoinDatabase.applyKey`). The DB file is `koin_v2.sqlite`, so the old `koin.db` stays untouched until step 6.

## Layout
```
lib/data/
├── db/app_database.dart        @DriftDatabase, schemaVersion, migrations, SQLCipher key setup
├── db/tables/*.dart            one file per table
├── db/daos/*.dart              queries per area (TransactionsDao, AccountsDao, BillsDao, …)
├── models/                     app-side read models (TransactionView, AccountSummary, MonthTotals…)
├── mappers/engine_mapper.dart  koin_engine models ↔ drift rows (the ONLY place that knows both)
└── repositories/*.dart         what controllers use: streams + commands
```

## Schema (v1 of the new DB file)

| Table | Columns (key ones) |
|---|---|
| `sms_log` | `sms_key` PK, sender, body, timestamp_ms, status (`txn`, `rejected`, `bill`, `balance`, `duplicate`), reason, txn_id?, processed_at |
| `transactions` | `txn_id` PK, sms_key, payee_key (joins merchant_rules), txn_at (epoch ms, IST; sort/range), direction, type, amount_minor INT, currency, bank, reported_bank, account_last4, to_account, payee, payee_type, merchant_raw, vpa, reference, ref_partial, balance_minor, available_minor, credit_limit_minor, channel, is_from_card, txn_date, date_source, **category** (engine), **category_user** (override), notes, tags (JSON), **excluded**, lat, lng (later), confidence, template, created_at, updated_at |
| `accounts` | id PK, bank, account_last4 (unique together), display_name, kind (savings, card, wallet, cash), latest_balance_minor, balance_as_of, hidden |
| `balance_snapshots` | id PK, account_id FK, as_of, balance_minor, available_minor, credit_limit_minor, source, txn_id? |
| `bills` | `bill_id` PK, kind, biller, amount_due_minor, min_due_minor, due_date, account_last4, status (`due`, `paid`, `dismissed`), sms_key, created_at |
| `merchant_rules` | payee_key PK (normalized payee/vpa), category, created_at |
| `settings` | key PK, value (JSON); onboarding flags, profile, theme, location toggle |

Indexes: `transactions(txn_date)`, `transactions(direction, txn_date)`, `transactions(category)`,
`transactions(account_last4, bank)`, `bills(due_date, status)`.

**Rules**
- Money is always `*_minor INTEGER` (paise). Never REAL.
- **Displayed category** = `category_user ?? merchant_rules[payee_key] ?? category`, resolved in the repository.
- **Totals** come from SQL (`SUM` by month, category or account) in DAOs, not loops in controllers.
- **Migration v1 → v2:** the data is derived from SMS, so drop the old tables, create v2, set a flag `needs_reimport`,
  and run a full import on next launch. Settings (onboarding flags, profile) are copied over.

## Repositories (examples)
- `TransactionRepository`: `watchMonth(month)`, `watchRecent(n)`, `watchById(id)`, `setCategory(id, cat, {remember})`,
  `setNotes`, `setExcluded`, `watchTotals(month)`
- `AccountRepository`: `watchAll()`, `rename`, `hide`
- `BillRepository`: `watchUpcoming()`, `markPaid`, `dismiss`
- `SmsLogRepository`: `insertBatch`, `pending()`, `missedReports()`
- `SettingsRepository`: typed getters and setters with defaults

## Multi-isolate
The background SMS service and the UI share one DB via drift's `shareAcrossIsolates` / `DriftIsolate`. No
second connection, and no locking bugs.

## Done when
- `build_runner` generates cleanly, and `flutter analyze` shows 0 issues
- repository tests pass on an in-memory DB (insert, upsert idempotency, totals, category override, migration)
- the DB file is encrypted (unreadable without the key) and the key lives in the Keystore
