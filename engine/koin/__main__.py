"""CLI.

  python -m koin parse "Sent Rs.250.00 From HDFC Bank A/C *1234 To SHOP On 12/10/26 Ref 612345678901 Not You?..." --sender VM-HDFCBK-S
  python -m koin run ../data/raw/Bankbox_*.xlsx --out ../data/output
"""
from __future__ import annotations

import argparse
import glob
import json
import sys
from pathlib import Path

from .categorize import Categorizer
from .engine import parse
from .loaders import load_any, write_outputs
from .models import Sms
from .pipeline import run


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="koin", description="Indian bank SMS -> structured transactions")
    sub = ap.add_subparsers(dest="cmd", required=True)
    p1 = sub.add_parser("parse", help="parse one SMS and print JSON")
    p1.add_argument("body")
    p1.add_argument("--sender", default="")
    p1.add_argument("--ts", type=int, default=0, help="epoch ms")
    p2 = sub.add_parser("run", help="parse files (Bankbox .xlsx, .tsv, .jsonl) end to end")
    p2.add_argument("inputs", nargs="+")
    p2.add_argument("--out", default="out")
    p2.add_argument("--learned", help="JSON file of merchant->category corrections")
    p2.add_argument("--own-name", action="append", default=[], help="your name as banks print it (helps self-transfer linking)")
    a = ap.parse_args(argv)

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if a.cmd == "parse":
        r = parse(Sms(a.body, a.sender, a.ts))
        t = r.transaction
        if t:
            t.category = Categorizer().categorize(t)
        print(json.dumps(t.to_dict() if t else {"rejected": r.rejected.reason}, indent=1, ensure_ascii=False))
        return 0

    paths = [Path(p) for pat in a.inputs for p in (glob.glob(pat) or [pat])]
    res = run(load_any(paths), Categorizer(Path(a.learned) if a.learned else None), set(a.own_name))
    write_outputs(res, Path(a.out))
    s = res.summary
    print(f"SMS {s['sms_total']} -> transactions {s['sms_transactions']} -> unique {s['unique_transactions']} "
          f"(duplicates removed {s['duplicates_removed']}, self-transfer pairs {s['self_transfer_pairs']}); rejected {s['sms_rejected']}")
    print("written to", Path(a.out).resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
