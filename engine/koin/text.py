"""Text helpers: normalisation, money, dates, sender IDs."""
from __future__ import annotations

import datetime as _dt
import re
import unicodedata
from decimal import Decimal, InvalidOperation
from typing import Optional

MAX_BODY = 16 * 1024  # real SMS are < 2 KB; refuse pathological input
# Indian bank SMS: all clock times are IST. Fixed offset, so results never depend on the machine timezone.
IST = _dt.timezone(_dt.timedelta(hours=5, minutes=30))


def ist_from_ms(ts_ms: int) -> "_dt.datetime":
    """Epoch ms -> naive IST datetime."""
    return _dt.datetime.fromtimestamp(ts_ms / 1000, tz=IST).replace(tzinfo=None)


def normalize(body: str) -> str:
    """NFKC (folds SBI's styled 𝗌𝗉𝖾𝗇𝗍 into 'spent'), collapse whitespace."""
    s = unicodedata.normalize("NFKC", body or "")
    s = s.replace(" ", " ")
    # Devanagari/other Indic digits (२५,०००.००) -> ASCII so amounts, accounts and dates parse.
    if not s.isascii():
        s = "".join(str(unicodedata.decimal(ch)) if not ch.isascii() and unicodedata.decimal(ch, None) is not None else ch for ch in s)
        s = s.replace("।", ". ")
    return re.sub(r"\s+", " ", s).strip()


def to_decimal(raw: Optional[str]) -> Optional[Decimal]:
    """'1,25,000.50' -> Decimal('125000.50'). Tolerates trailing dots, leading '.'."""
    if raw is None:
        return None
    s = raw.replace(",", "").strip().rstrip(".")
    if s.startswith("."):
        s = "0" + s
    if not s:
        return None
    try:
        d = Decimal(s)
    except InvalidOperation:
        return None
    return d if d.is_finite() else None


# --- sender IDs -------------------------------------------------------------------------

_DLT = re.compile(r"^(?:[A-Z]{2}-)?([A-Z0-9]{3,11})(?:-([STPG]))?$")


def sender_parts(sender: str) -> tuple[str, Optional[str]]:
    """'AD-HDFCBK-S' -> ('HDFCBK', 'S'); 'VK-IOBCHN' -> ('IOBCHN', None); 'HDFCBK' -> ('HDFCBK', None)."""
    s = (sender or "").strip().upper().replace(" ", "")
    m = _DLT.match(s)
    if m:
        return m.group(1), m.group(2)
    return s, None


def is_personal_number(sender: str) -> bool:
    return bool(re.fullmatch(r"\+?\d{10,13}", (sender or "").replace(" ", "")))


# --- dates ------------------------------------------------------------------------------

_DATE_FORMATS = (
    "%d/%m/%y", "%d-%m-%y", "%d-%m-%Y", "%d/%m/%Y", "%Y-%m-%d", "%Y:%m:%d", "%d%b%y", "%d-%b-%y",
    "%d-%b-%Y", "%d/%b/%Y", "%d/%b/%y", "%d-%B-%Y", "%d-%B-%y", "%d-%B,-%Y", "%d %b %Y", "%d%b%Y", "%d%m%y", "%d.%m.%Y", "%d.%m.%y",
)
_TIME_FORMATS = ("%H:%M:%S", "%H:%M", "%I:%M:%S %p", "%I:%M %p")


def iso_date(d: Optional[str], t: Optional[str] = None) -> Optional[str]:
    if not d:
        return None
    d = d.strip()
    day = None
    for f in _DATE_FORMATS:
        try:
            day = _dt.datetime.strptime(d, f).date()
            break
        except ValueError:
            continue
    if day is None:
        return None
    if t:
        for f in _TIME_FORMATS:
            try:
                tm = _dt.datetime.strptime(t.strip().upper(), f).time()
                return _dt.datetime.combine(day, tm).isoformat()
            except ValueError:
                continue
    return day.isoformat()


def ms_to_iso(ts_ms: int) -> Optional[str]:
    if not ts_ms:
        return None
    return ist_from_ms(ts_ms).isoformat(timespec="seconds")


# A loose date finder for the generic extractor.
DATE_RE = re.compile(
    r"\b(\d{4}-\d{2}-\d{2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[-/ ]?[A-Za-z]{3,9}[-/ ,]*\d{2,4})"
    r"(?:[ ,:]+(?:at )?(\d{1,2}:\d{2}(?::\d{2})?(?: ?[AaPp][Mm])?))?"
)


def find_date(text: str) -> Optional[str]:
    for m in DATE_RE.finditer(text):
        iso = iso_date(m.group(1).replace(" ", "-") if re.search(r"[A-Za-z]", m.group(1)) else m.group(1), m.group(2))
        if iso:
            return iso
    return None
