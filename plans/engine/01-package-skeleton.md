# Step 1: `koin_engine` package skeleton

Create a pure-Dart package inside the app repo, with the data models and the public API (stubs that throw
`UnimplementedError`). Nothing in the app uses it yet.

## Layout

```
packages/koin_engine/
├── pubspec.yaml              name: koin_engine; sdk ^3.8; deps: crypto, unorm_dart; dev: test, lints
├── analysis_options.yaml     same strict rules as the app
├── README.md                 what it does, API, how to update, golden-test workflow
├── lib/
│   ├── koin_engine.dart      the ONLY public import (exports API + models)
│   └── src/
│       ├── api/engine.dart           KoinEngine (parse, reconcile, categorize)
│       ├── models/                   sms.dart, transaction.dart, parse_result.dart, bill.dart,
│       │                             balance_snapshot.dart, rejection.dart, enums.dart, money.dart
│       ├── text/                     (step 3) normalize, money, dates, sender ids
│       ├── banks/                    (step 3) bank registry + exact templates
│       ├── parse/                    (step 3) filters, generic extractor, payee, bills
│       ├── batch/                    (step 3) dedupe, self-transfers, account bank fix, balances
│       ├── categorize/               (step 3) categorizer + keyword index
│       └── data/keywords.dart        (step 3) generated from keywords.json (const map)
└── test/
    ├── models_test.dart
    └── golden/                       (step 2) *.jsonl fixtures + golden_test.dart
```

App side: `pubspec.yaml` gets `koin_engine: { path: packages/koin_engine }`. It's not imported anywhere yet.

## Models (immutable, `final` fields, `==`/`hashCode`, `toJson`/`fromJson`)

| Model | Fields |
|---|---|
| `Sms` | `body`, `sender`, `timestampMs`, `smsId?` |
| `Money` | `int minor` (paise), `String currency` (default `INR`); helpers: `parse("1,25,000.50")`, `format` |
| `TxnDirection` | `debit`, `credit` |
| `TxnType` | `expense`, `income`, `creditCard`, `transfer`, `investment` |
| `PayeeType` | `merchant`, `person`, `unknown` |
| `KoinTransaction` | `txnId`, `direction`, `type`, `amount: Money`, `bank`, `reportedBank?`, `accountLast4?`, `toAccount?`, `payee?`, `payeeType`, `merchantRaw?`, `vpa?`, `reference?`, `refPartial`, `balance?`, `available?`, `creditLimit?`, `channel?`, `isFromCard`, `txnDate`, `dateSource`, `category`, `confidence`, `template`, `sender`, `smsBody`, `smsTimestampMs`, `smsId?`, `duplicateOf?` |
| `Rejection` | `reason` (enum: otp, promo, failed, pending, futureDebit, reminderDue, collectRequest, …), `bank?` |
| `Bill` | `billId`, `kind` (creditCard, loan, utility, telecom, insurance, other), `biller`, `amountDue`, `minDue?`, `dueDate?`, `accountLast4?`, `sender`, `smsBody`, `timestampMs` |
| `BalanceSnapshot` | `bank`, `accountLast4?`, `asOf`, `balance?`, `available?`, `creditLimit?`, `source`, `txnId?` |
| `ParseResult` | `transaction?` / `rejection?` / `bill?` / `balance?` (exactly one of transaction or rejection) |
| `ReconcileResult` | `kept`, `duplicates` (txn + reason + duplicateOf), `selfTransfers` (pairs) |

Field names mirror the Python `to_dict()` (snake_case in JSON), so golden files compare 1:1.

## Public API

```dart
class KoinEngine {
  KoinEngine({KeywordTable? keywords});            // default: built-in table
  ParseResult parse(Sms sms);
  ReconcileResult reconcile(List<KoinTransaction> incoming, {List<KoinTransaction> existing = const [],
                            Set<String> ownNames = const {}});
  String categorize(KoinTransaction t, {List<UserRule> rules = const [], Map<String, String> learned = const {}});
  List<BalanceSnapshot> balances(List<KoinTransaction> txns);
}
```

## Done when
- `dart analyze packages/koin_engine` shows 0 issues and `dart test` passes the model round-trip tests
- the app still builds and `flutter analyze` shows 0 issues
- the README explains the API and the update workflow
