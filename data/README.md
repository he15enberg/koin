# data/: private, never committed

Everything in this folder except this file is git-ignored. It holds real bank SMS and data derived from them.

| Folder | Contents |
|---|---|
| `raw/` | SMS exports (for example `Bankbox_*.xlsx`) |
| `ground_truth/` | hand-validated labels: `sms_ground_truth.jsonl` / `.csv`, the PennyWise comparison |
| `output/` | engine output: `transactions.*`, `rejected.csv`, `duplicates.csv`, `bills.csv`, `balances.csv`, `summary.json` |
| `screenshots/` | screenshots of other apps used in the research |
| `private_terms.txt` | your own name, phone, employer and similar terms, for `tools/leak_scan.py` |

**Using it:**
- `engine/tests/test_ground_truth.py` and `tools/eval_generic.py` read `ground_truth/sms_ground_truth.jsonl`, or the path in the `KOIN_GROUND_TRUTH` environment variable. They are skipped when it's absent.
- To rebuild the ground truth from raw exports, run `python tools/ground_truth/structure.py tools/ground_truth data/raw data/ground_truth/structured.json`.
