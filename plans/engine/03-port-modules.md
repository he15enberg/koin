# Step 3: port the engine, module by module

Port each Python module to Dart in dependency order. After each module, its golden file must pass before
moving on.

## Module map

| Order | Python (`engine/koin`) | Lines | Dart (`lib/src/…`) | Golden file |
|---|---|---|---|---|
| 1 | `text.py` (normalize, money, dates, sender ids) | 108 | `text/normalize.dart`, `text/money.dart`, `text/dates.dart`, `text/sender.dart` | `text.jsonl` |
| 2 | `models.py` | 141 | `models/*` (from step 1) | (round-trip) |
| 3 | `banks.py` (27 banks, 33 exact templates, post-processors) | 213 | `banks/registry.dart`, `banks/templates/{hdfc,iob,bob,sbi}.dart` | `parse_unit` (template rows) |
| 4 | `filters.py` (non-transaction rules, promo-tail strip) | 84 | `parse/filters.dart` | `parse_unit` (rejections) |
| 5 | `generic.py` (amount, FX, direction, merchant, ref, account, balance) | 229 | `parse/generic.dart` | `parse_unit`, `parse_external`, `parse_synthetic` |
| 6 | `payee.py` | 133 | `parse/payee.dart` | `payee.jsonl` |
| 7 | `bills.py` | 87 | `parse/bills.dart` | `bills.jsonl` |
| 8 | `engine.py` (`parse()` pipeline, date sanity check, txn id) | 156 | `api/engine.dart` | all `parse_*` |
| 9 | `categorize.py` + `keywords.json` (~1,680 keywords) | 167 | `categorize/categorizer.dart`, `categorize/keyword_index.dart`, `data/keywords.dart` (generated) | `categorize.jsonl` |
| 10 | `dedupe.py` + `accounts.py` | 222 | `batch/dedupe.dart`, `batch/self_transfer.dart`, `batch/accounts.dart` | `reconcile.jsonl` |

Not ported: `pipeline.py` and `loaders.py` (file I/O; the app's ingestion layer does this), and `__main__.py`.
A tiny `bin/koin_parse.dart` CLI is added for debugging only.

## Python → Dart differences to handle

| Python | Dart | Approach |
|---|---|---|
| `(?P<name>…)` named groups (123 uses) | `(?<name>…)` | Mechanical rewrite with a script, then review |
| Scoped inline flag `(?i:…)` (1 use) | Not supported | Rewrite as a character class / alternation |
| `re.fullmatch` | No equivalent | Compile as `^(?:…)$` |
| `re.I`, `re.S` | `caseSensitive: false`, `dotAll: true` | Per pattern |
| `\b` is Unicode-aware | `\b` is ASCII (JS semantics) | Fine for English SMS; tests cover the edge cases |
| `Decimal` | `int` minor units | All money math in paise; parse strings straight to paise |
| `unicodedata.normalize('NFKC')` | `unorm_dart` (`nfkc`) | Covers styled SBI text (𝗌𝗉𝖾𝗇𝗍 → spent) and Indic digits |
| `hashlib.sha1` | `package:crypto` | Same input string, so txn ids match Python exactly |
| `datetime.strptime` formats | Hand-written parser for the 18 formats used | Golden-tested (`text.jsonl`) |
| Dict ordering, sorted keyword alternation | Same, explicitly sorted | Longest-keyword-wins must match |

**keywords.json:** a small script generates `data/keywords.dart` (a const map) so the package has no asset or I/O
dependency. Re-run it when keywords change.

## Performance target
- `parse()` ≤ 0.3 ms per SMS on a mid-range phone, so 6,000 SMS import in ~2 s on a background isolate
- precompile every RegExp once (static finals), never inside loops

## Done when
- every golden file passes, 100% equal to Python
- the 268 Python test cases are mirrored as readable Dart unit tests (the key ones per module)
- `dart analyze` shows 0 issues, and the benchmark test meets the performance target
