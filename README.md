# Koin: SMS parser engine

The engine behind **Koin**, a personal expense tracker. It reads Indian bank SMS and returns structured data: transactions, bill reminders and account balances. It runs on the device, uses only the Python standard library, and sends no data anywhere.

> Branch `koin-parser-engine` of [he15enberg/koin](https://github.com/he15enberg/koin). The Flutter app lives on `main`. This branch holds the engine, its tests, tools and research docs.

## What it does

```
bank SMS ──► sender → bank ──► exact bank template ─┐
                                                    ├─► filter non-transactions (OTP, failed, promo, future debit…)
                    generic extractor (any bank) ───┘          │
                                                               ▼
                       transaction: amount, direction, account, payee, ref, balance, date, category
                       or bill reminder (biller, amount due, min due, due date)
                       or balance snapshot
batch ──► dedupe (double SMS, same ref, card-payment pairs) ──► self-transfer linking ──► bank attribution
```

- **Scope:** SMS in, data out. Storage, user corrections, budgets, recurring detection, reminders and charts belong to the app.
- **Categories:** 12 debit and 13 credit categories, with about 1,680 keywords in `engine/koin/keywords.json`.
- **Accuracy:**
  - English out-of-sample sets: 98–100% of transactions found, with 0 false positives.
  - Amount and direction: 100% on every set.
  - Details: [engine/README.md](engine/README.md).

## Quick start

```bash
cd engine
pip install -e ".[dev]"            # or just run in place: no dependencies
python -m koin parse "Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY On 09/10/25 Ref 612345678901" --sender VM-HDFCBK-S
python -m koin run "../data/raw/*.xlsx" --out ../data/output     # Bankbox exports (needs openpyxl), .tsv or .jsonl
python -m pytest                   # 268 tests
```

## Repository layout

| Path | What | In git? |
|---|---|---|
| `engine/` | the `koin` package, tests, `pyproject.toml`, third-party notices | ✅ |
| `tools/` | benchmarks (`bench.py`, `eval_ext.py`), dataset downloader, ground-truth labelling scripts, `leak_scan.py` | ✅ |
| `docs/` | research: architecture study, PennyWise bug report, public datasets review, axio teardown | ✅ |
| `data/` | **private**: raw SMS exports, labelled ground truth, engine output, screenshots | ❌ ignored (only `data/README.md`) |
| `external/` | third-party clones (PennyWise, kharcha-core) and downloaded datasets | ❌ ignored |

## Privacy rules

1. Real SMS and anything derived from them stay in `data/`, which git ignores.
2. Test SMS are synthetic, or come from MIT-licensed public projects (see `engine/THIRD_PARTY_NOTICES.md`).
3. Before every commit, run `python tools/leak_scan.py`. It checks everything git would commit against the private data and fails on any match.

## Licence notes

`engine/koin` is clean-room code: no PennyWise (AGPL-3.0) code was copied. Third-party test data is listed in `engine/THIRD_PARTY_NOTICES.md`.
