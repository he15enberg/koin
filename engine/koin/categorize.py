"""Categorisation: user rules > learned merchant map > keywords (per direction) > defaults.

Debits and credits have separate category lists (keywords.json). Matching is whole-word, plurals included,
and the longest matching keyword wins across categories ("swiggy instamart" -> Groceries beats "swiggy" -> Food).
Short keywords never fire inside longer words (the class of bug behind PennyWise's "observes" -> "bse").
"""
from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Optional

from .models import ParsedTransaction, TxnType

KEYWORDS_FILE = Path(__file__).with_name("keywords.json")
DEBIT_DEFAULT, CREDIT_DEFAULT = "Other", "Credit"
DEBIT_TRANSFER, CREDIT_TRANSFER = "Transfer", "A/C Transfer"


def normalize_merchant(raw: Optional[str]) -> str:
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9/&+.' ]+", " ", (raw or "").lower())).strip()


class KeywordIndex:
    """One compiled alternation per direction; returns the category of the longest whole-word hit."""

    def __init__(self, table: dict[str, list[str]], suffix_words: tuple[str, ...] = ()):
        self.cat_of: dict[str, str] = {}
        self.order = {c: i for i, c in enumerate(table)}
        for cat, kws in table.items():
            for kw in kws:
                self.cat_of.setdefault(normalize_merchant(kw), cat)
        alts = sorted((k for k in self.cat_of if k), key=len, reverse=True)
        self.rx = re.compile(r"(?<![a-z0-9])(" + "|".join(re.escape(k) for k in alts) + r")(?:e?s)?(?![a-z0-9])")
        self.prefix: dict[str, list[str]] = {}
        for k in alts:
            if " " not in k and len(k) >= 4 and k.isalnum():
                self.prefix.setdefault(k[:4], []).append(k)
        self.suffixes = sorted((s for s in suffix_words if s in self.cat_of), key=len, reverse=True)

    def match_suffix(self, text: str) -> Optional[str]:
        """Shop word glued to a name: 'SRIRAMSTORES' -> stores. Only for a short list of generic shop words."""
        for tok in text.split():
            for s in self.suffixes:
                if len(tok) > len(s) + 2 and tok.endswith(s):
                    return self.cat_of[s]
        return None

    def match(self, text: str, by_order: bool = False) -> Optional[str]:
        """Payee names: the longest keyword wins (most specific brand). SMS narration (by_order=True): the first category
        in list order wins, so "cashback for Airtel bill payment" is Rewards, not Bill Payment."""
        best = None
        for m in self.rx.finditer(text):
            k = m.group(1)
            if best is None:
                best = k
                continue
            ko, bo = self.order[self.cat_of[k]], self.order[self.cat_of[best]]
            if by_order:
                if ko < bo or (ko == bo and len(k) > len(best)):
                    best = k
            elif len(k) > len(best) or (len(k) == len(best) and ko < bo):
                best = k
        return self.cat_of[best] if best else None

    def match_vpa(self, vpa: Optional[str]) -> Optional[str]:
        """'swiggyupi@axb' -> swiggy. Only the handle before '@', only 4+ letter single-word keywords."""
        if not vpa or "@" not in vpa:
            return None
        handle = re.sub(r"[^a-z0-9]", "", vpa.split("@")[0].lower())
        for k in self.prefix.get(handle[:4], []):           # longest first
            if handle.startswith(k):
                return self.cat_of[k]
        return None


def load_keywords(path: Path = KEYWORDS_FILE) -> dict[str, dict[str, list[str]]]:
    d = json.loads(path.read_text(encoding="utf-8"))
    return {"debit": d["debit"], "credit": d["credit"], "suffix_words": d.get("suffix_words", [])}


@dataclass
class Rule:
    """field: merchant | vpa | body | bank | channel ; op: contains | equals | regex ; plus optional amount bounds and direction."""
    field: str
    op: str
    value: str
    category: str
    min_amount: Optional[float] = None
    max_amount: Optional[float] = None
    direction: Optional[str] = None


class Categorizer:
    def __init__(self, learned_path: Optional[Path] = None, rules: Optional[list[Rule]] = None, keywords: Optional[dict] = None):
        self.learned_path = learned_path
        self.learned: dict[str, str] = {}
        if learned_path and learned_path.exists():
            self.learned = json.loads(learned_path.read_text(encoding="utf-8"))
        self.rules = rules or []
        kw = keywords or load_keywords()
        self.index = {side: KeywordIndex(kw[side], tuple(kw.get("suffix_words", ()))) for side in ("debit", "credit")}
        self.categories = {side: list(dict.fromkeys(list(kw[side]) + [DEBIT_DEFAULT if side == "debit" else CREDIT_DEFAULT]))
                           for side in ("debit", "credit")}

    def learn(self, merchant: str, category: str) -> None:
        key = normalize_merchant(merchant)
        if key:
            self.learned[key] = category
            if self.learned_path:
                self.learned_path.write_text(json.dumps(self.learned, indent=1, ensure_ascii=False), encoding="utf-8")

    def _rule_hit(self, r: Rule, t: ParsedTransaction) -> bool:
        if r.direction and r.direction != t.direction:
            return False
        val = {"merchant": t.merchant, "vpa": t.vpa, "body": t.sms_body, "bank": t.bank_name, "channel": t.channel}.get(r.field) or ""
        a = float(t.amount)
        if r.min_amount is not None and a < r.min_amount or r.max_amount is not None and a > r.max_amount:
            return False
        if r.op == "equals":
            return val.lower() == r.value.lower()
        if r.op == "regex":
            return re.search(r.value, val, re.I) is not None
        return r.value.lower() in val.lower()

    def categorize(self, t: ParsedTransaction) -> str:
        side = t.direction or ("credit" if t.type == TxnType.INCOME else "debit")
        for r in self.rules:
            if self._rule_hit(r, t):
                return r.category
        key = normalize_merchant(t.merchant or t.vpa)
        if key in self.learned:
            return self.learned[key]
        if t.type == TxnType.TRANSFER:
            return CREDIT_TRANSFER if side == "credit" else DEBIT_TRANSFER
        idx = self.index[side]
        payee = " ".join(normalize_merchant(x) for x in (t.merchant, t.vpa) if x)
        cat = (idx.match(payee) if payee else None) or idx.match_vpa(t.vpa) or (idx.match_suffix(normalize_merchant(t.merchant)) if t.merchant else None)
        if cat:
            return cat
        if t.channel == "ATM" and side == "debit":
            return "Other"
        # No payee keyword: read the SMS narration itself (footers stripped, so "Cheque deposits are subject to clearing" never counts).
        from .generic import FOOTER
        body = normalize_merchant(FOOTER.sub("", t.sms_body or ""))
        cat = idx.match(body, by_order=True) if (side == "credit" or not payee) else None
        if cat:
            return cat
        if side == "debit":
            if t.type == TxnType.INVESTMENT:
                return "Investment"
            if self._looks_like_person(t):
                return DEBIT_TRANSFER
            return DEBIT_DEFAULT
        return CREDIT_DEFAULT

    @staticmethod
    def _looks_like_person(t: ParsedTransaction) -> bool:
        if t.merchant:
            name = normalize_merchant(t.merchant)
            return bool(re.fullmatch(r"(?:mr\.? |mrs\.? |ms\.? |dr\.? )?[a-z.]+(?: [a-z.]+){0,5}", name))
        if t.vpa:
            user = t.vpa.split("@")[0].lower()
            return not re.match(r"(?:paytmqr|q\d|bharatpe|gpay-|phonepe|merchant|\d{10})", user)
        return False
