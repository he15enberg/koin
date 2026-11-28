"""Input loaders (Bankbox xlsx, TSV, JSONL, plain text) and output writers (JSONL, CSV, summary JSON)."""
from __future__ import annotations

import csv
import datetime as _dt
import json
from pathlib import Path
from typing import Iterable, Iterator

from .models import Sms


def _ts(dt: str) -> int:
    for f in ("%d-%m-%Y %H:%M:%S", "%Y-%m-%d %H:%M:%S", "%Y-%m-%dT%H:%M:%S"):
        try:
            return int(_dt.datetime.strptime(dt, f).timestamp() * 1000)
        except (ValueError, TypeError):
            continue
    return 0


def load_bankbox_xlsx(path: Path) -> Iterator[Sms]:
    """Bankbox export: S.No | Date & Time | Sender | Bank Code | Bank Name | SMS Body | Read Status | SMS ID."""
    import openpyxl
    ws = openpyxl.load_workbook(path, read_only=True, data_only=True).worksheets[0]
    for i, r in enumerate(ws.iter_rows(values_only=True)):
        if i == 0 or not r or not r[5]:
            continue
        sid = f"{path.stem}:{int(float(r[7])) if r[7] else i}"
        yield Sms(body=str(r[5]), sender=str(r[2] or ""), timestamp_ms=_ts(str(r[1] or "")), sms_id=sid)


def load_tsv(path: Path) -> Iterator[Sms]:
    """Columns: sender <TAB> body [<TAB> epoch_ms or 'dd-mm-yyyy HH:MM:SS']. '\\n' in body is unescaped."""
    for i, line in enumerate(path.read_text(encoding="utf-8").splitlines()):
        if not line.strip() or line.startswith("#"):
            continue
        p = line.split("\t")
        ts = p[2] if len(p) > 2 else "0"
        yield Sms(body=p[1].replace("\\n", "\n"), sender=p[0], timestamp_ms=int(ts) if ts.isdigit() else _ts(ts), sms_id=f"{path.stem}:{i+1}")


def load_jsonl(path: Path) -> Iterator[Sms]:
    """One object per line with keys body, sender, and optionally timestamp_ms / sms_dt / sms_id."""
    for i, line in enumerate(path.read_text(encoding="utf-8").splitlines()):
        if line.strip():
            o = json.loads(line)
            yield Sms(body=o["body"], sender=o.get("sender", ""), timestamp_ms=o.get("timestamp_ms") or _ts(o.get("sms_dt", "")),
                      sms_id=str(o.get("sms_id") or o.get("row_id") or i + 1))


def load_any(paths: Iterable[Path]) -> list[Sms]:
    out: list[Sms] = []
    for p in paths:
        suffix = p.suffix.lower()
        if suffix == ".xlsx":
            out.extend(load_bankbox_xlsx(p))
        elif suffix in (".tsv", ".txt"):
            out.extend(load_tsv(p))
        elif suffix in (".jsonl", ".json"):
            out.extend(load_jsonl(p))
        else:
            raise ValueError(f"unsupported input: {p}")
    return out


TXN_COLS = ["txn_id", "sms_id", "txn_date", "date_source", "direction", "type", "amount", "currency", "category", "payee", "payee_type", "merchant", "vpa", "reference",
            "ref_partial", "account_last4", "to_account", "balance", "available", "credit_limit", "bank_name", "reported_bank", "is_from_card",
            "channel", "template", "confidence", "sender", "sms_body"]


def write_outputs(res, out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    with open(out_dir / "transactions.jsonl", "w", encoding="utf-8") as f:
        for t in res.transactions:
            f.write(json.dumps(t.to_dict(), ensure_ascii=False) + "\n")
    with open(out_dir / "transactions.csv", "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=TXN_COLS, extrasaction="ignore")
        w.writeheader()
        for t in res.transactions:
            w.writerow(t.to_dict())
    with open(out_dir / "rejected.csv", "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=["sms_id", "reason", "bank_name", "sender", "sms_body"], extrasaction="ignore")
        w.writeheader()
        for r in res.rejected:
            w.writerow(r.to_dict())
    with open(out_dir / "duplicates.csv", "w", newline="", encoding="utf-8-sig") as f:
        w = csv.writer(f)
        w.writerow(["txn_id", "duplicate_of", "sms_id", "reason", "amount", "type", "reference", "sms_body"])
        for t, why in res.duplicates:
            w.writerow([t.txn_id, t.duplicate_of, t.sms_id, why, str(t.amount), t.type.value, t.reference, t.sms_body])
    for name, rows in (("bills.csv", getattr(res, "bills", [])), ("balances.csv", getattr(res, "balances", []))):
        dicts = [r.to_dict() for r in rows]
        with open(out_dir / name, "w", newline="", encoding="utf-8-sig") as f:
            if dicts:
                w = csv.DictWriter(f, fieldnames=list(dicts[0]))
                w.writeheader()
                w.writerows(dicts)
    (out_dir / "summary.json").write_text(json.dumps(res.summary, indent=1, ensure_ascii=False), encoding="utf-8")
