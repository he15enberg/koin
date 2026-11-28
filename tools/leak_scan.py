"""Privacy gate: fail if any file that git would commit contains a value from the private data.

    python tools/leak_scan.py            # scans tracked + untracked-but-not-ignored files (what `git add -A` would add)
    python tools/leak_scan.py some/dir   # scans a folder instead

It builds a token list from data/ground_truth/sms_ground_truth.jsonl (account digits, references, UPI handles, merchant
names, long numbers in SMS bodies) plus the optional data/private_terms.txt (one term per line: your name, phone,
employer, city...). Public helplines and brand names are allowed. Exit code 1 if anything matches.
Run it before every commit. It only works on a machine that has the private data.
"""
import json
import os
import re
import subprocess
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GT = os.environ.get("KOIN_GROUND_TRUTH", os.path.join(REPO, "data", "ground_truth", "sms_ground_truth.jsonl"))
TERMS = os.path.join(REPO, "data", "private_terms.txt")
ALLOW = {"18002586161", "7308080808", "1800111109", "18001234", "18005700", "09449112211", "150000",   # public helplines
         "100000",                                                  # ₹1,000 in paise / 1 lakh: too common to be personal
         # public brands / generic phrases that also appear as merchant names
         "amazon pay", "amazon india", "swiggy limited", "swiggy ltd", "credit card payment", "tax/bill payment", "aditya birla health",
         "chennai metro", "google india", "google india digital", "google india digital services", "google india service",
         "indian railways", "hdfc atm", "tasmac shop", "t and t"}
MIN_LEN = 5


def tokens() -> set[str]:
    if not os.path.exists(GT):
        sys.exit(f"private ground truth not found at {GT}; cannot scan")
    tok = set()
    for line in open(GT, encoding="utf-8"):
        if not line.strip():
            continue
        r = json.loads(line)
        for k in ("accountLast4", "toAccount", "reference", "vpa", "linked_full_ref"):
            v = r.get(k)
            if v and len(str(v)) >= 4:
                tok.add(str(v).lower())
        m = (r.get("merchant") or "").lower()
        if len(m) >= MIN_LEN and (" " in m or any(c.isdigit() for c in m) or "@" in m or "." in m):
            tok.add(m)          # multi-word / handle-like merchant names (single common words are too noisy)
        tok.update(re.findall(r"\d{6,}", r.get("body", "")))
    if os.path.exists(TERMS):
        tok.update(t.strip().lower() for t in open(TERMS, encoding="utf-8") if t.strip() and not t.startswith("#"))
    return tok - ALLOW


def files(arg):
    if arg:
        return [os.path.join(dp, f) for dp, _, fs in os.walk(arg) for f in fs if "__pycache__" not in dp]
    out = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"], cwd=REPO, capture_output=True, text=True, check=True)
    return [os.path.join(REPO, p) for p in out.stdout.splitlines() if p.strip()]


def main():
    tok = tokens()
    # Long digit runs (refs, UTRs, phone numbers) are matched anywhere, because banks glue them to letters
    # ("HDFCN10000000000000001"). Everything else is matched as a whole word.
    rx = [(t, re.compile(re.escape(t) if (t.isdigit() and len(t) >= 8)
                         else r"(?<![a-z0-9])" + re.escape(t) + r"(?![a-z0-9])")) for t in tok]
    bad = 0
    for f in files(sys.argv[1] if len(sys.argv) > 1 else None):
        if f.lower().endswith((".xlsx", ".png", ".jpg", ".jpeg", ".pdf")):
            print("BINARY/DATA FILE WOULD BE COMMITTED:", os.path.relpath(f, REPO))
            bad += 1
            continue
        try:
            s = open(f, encoding="utf-8").read().lower()
        except (UnicodeDecodeError, FileNotFoundError):
            continue
        hits = [t for t, r in rx if t in s and r.search(s)]
        if hits:
            bad += 1
            print(os.path.relpath(f, REPO), "->", sorted(hits)[:20])
    print(f"leak scan: {len(tok)} private tokens checked, {bad} file(s) flagged")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
