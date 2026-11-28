import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]            # engine/
sys.path.insert(0, str(ROOT))

# Optional private regression set (real SMS, never committed). Default location: <repo>/data/ground_truth/.
# Override with KOIN_GROUND_TRUTH=/path/to/sms_ground_truth.jsonl. If absent, tests/test_ground_truth.py is skipped.
_gt = os.environ.get("KOIN_GROUND_TRUTH")
GROUND_TRUTH = Path(_gt) if _gt else ROOT.parent / "data" / "ground_truth" / "sms_ground_truth.jsonl"
