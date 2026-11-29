# Step 6: switch the app to the new data and delete the old engine

> **As built:** `lib/bootstrap.dart` opens the encrypted DB (recreated if the key is lost) and registers
> repositories, `SettingsService` (reactive `AppSettings`) and `IngestionService`. `LegacyImport` copies the old
> `koin.db` settings once (forcing a fresh SMS import) and deletes it. Home, all-transactions (month chart,
> categories, merchants), detail (notes + "Expense" = counted toggle), accounts, dues and the Trends tab read live
> repository streams; totals are SQL. Registries: `lib/core/categories.dart`, `lib/core/bank_brands.dart`.
> Deleted: `lib/services/sms_engine`, `lib/data/local`, `sms-parser/`, `sqflite`, `flutter_sms_inbox`,
> `easy_sms_receiver`, `flutter_background_service`, FOREGROUND_SERVICE / WAKE_LOCK permissions.

Re-wire the existing screens to the new repositories and models (a functional switch only; the visual redesign
happens screen by screen later), then delete everything old.

## Field changes in the UI

| Old (`TransactionModel`) | New | Used in |
|---|---|---|
| `merchantName` | `payee` (fallback: VPA, then "Unknown") | list, box, detail, all-transactions controller |
| `smsType` (credit/debit/unknown) | `direction` (+ `type` for card / transfer badges) | list, box, detail, controllers |
| `amount` (double) | `amount.minor` → `Formatters.money(Money)` | list, box, detail, categories, merchants, controllers |
| `category` (old lowercase keys) | resolved category (one of the 25 new names) | list, box, detail, categories section |
| `bankCode`, `accountLastFourDigits` | `bank`, `accountLast4` | detail |
| `referenceNumber`, `messageAddress`, `messageBody` | `reference`, `sender`, `smsBody` | detail |
| `dateTime` | `txnDate` | list, detail, controllers |

## App-side registries (in `lib/core/`)
- `categories.dart`: the 25 categories with `name`, `direction`, `icon`, `color`, `countsAsIncome`
  (Salary, Business, Interest, Bank Deposit). Replaces `categoryData` in `formatters.dart`.
- `bank_logos.dart`: bank name → `assets/logos/*.png` (moved out of the old `bank_directory.dart`).

## Controllers
- `TransactionController` / `AllTransactionsController` read repository **streams** (no manual reload)
- Totals (spent this month, income, by category, by merchant) come from DAO queries
- Remove `Get.put(...)` inside `build()`; register via bindings

## Delete
- `lib/services/sms_engine/` (7 files, ~1,800 lines): parser, bank directory, classifier, merchant extractor, listeners
- `lib/data/local/` (old sqflite DB, models, repositories)
- `sms-parser/` (old Python mirror) and its `.gitignore` lines
- `sqflite`, and the unused SMS plugin(s)
- `plans/*-parser-notes.md` stay (research history)

## Done when
- `flutter analyze` shows 0 issues and all app and engine tests pass
- the app runs: onboarding → import → home shows real data, list and detail work, categories and merchants tabs show real totals
- no references to old types remain (`grep` for `SmsParser`, `TransactionModel`, `sqflite` → none)
- CLAUDE.md structure matches the code
