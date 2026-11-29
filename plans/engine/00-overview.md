# Engine port: overview

Replace the old in-app SMS parser (`lib/services/sms_engine/` and `sms-parser/`) with the Koin engine, ported from
Python to a separate pure-Dart package. At the same time, move storage to SQLite + drift + SQLCipher and add a clean
ingestion layer.

**Source of truth:** the Python engine on branch `koin-parser-engine` (`engine/koin`, 268 tests).

## Why

| Today | After |
|---|---|
| Parser mixed into the app (`lib/services/sms_engine`) and tied to app models | `packages/koin_engine`: pure Dart, no Flutter, no DB, with its own tests |
| Amounts as `double`, account = first 4 digits seen, amount = first "Rs" amount | Integer paise, correct account and amount, balance kept separate |
| credit / debit / unknown only | direction + type (expense, income, card spend, transfer, investment) |
| Double SMS counted twice | 5-step dedupe (IOB/BoB pairs, same ref, card-payment pairs, content window) |
| No accounts, bills, balances or user corrections | Engine emits bills and balance snapshots; DB stores accounts, bills, rules |
| Screens load data once | drift streams: screens update live |
| sqflite with hand-written SQL, unencrypted | drift (typed, migrations, multi-isolate) + SQLCipher |

## Target architecture

```
packages/koin_engine/      SMS → ParseResult (transaction | rejected | bill | balance); reconcile(); categorize()
lib/data/                  drift tables, DAOs, repositories (streams)
lib/ingestion/             first-run import, live listener, background service, re-scan
lib/features/…             screens + controllers (read repositories only)
```

Dependency direction: `features → data ← ingestion → koin_engine`. The engine knows nothing about the app.

## Steps

| # | Plan | Output | Gate |
|---|---|---|---|
| 1 | [01-package-skeleton.md](01-package-skeleton.md) | `packages/koin_engine` with models and public API stubs | `dart analyze` clean |
| 2 | [02-golden-fixtures.md](02-golden-fixtures.md) | JSONL golden files exported from the Python engine | Files generated, not hand-written |
| 3 | [03-port-modules.md](03-port-modules.md) | Full Dart port, module by module | Dart output == Python output on every golden |
| 4 | [04-database-drift.md](04-database-drift.md) | drift schema v2, DAOs, repositories, SQLCipher | Repository tests (in-memory DB) |
| 5 | [05-ingestion.md](05-ingestion.md) | Import, live, background, re-scan | On-phone import matches Python totals on real SMS |
| 6 | [06-app-switch-and-cleanup.md](06-app-switch-and-cleanup.md) | UI on new models; old engine and `sms-parser/` deleted | `flutter analyze` 0, tests green, app runs |

Branch: `engine-port` (from `cleanup`). Each step gets one commit, made only after the user says commit.

## Out of scope here
- Screen redesigns (done screen by screen afterwards; step 6 only re-wires fields)
- Location tagging and contacts (added with onboarding / transaction detail)
- Hindi / Hinglish SMS (out of scope for the engine)
