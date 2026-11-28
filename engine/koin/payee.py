"""Clean payee display names.

SMS name payees as raw text: "M/S.TEST VENTURES PRIVATE LIMITE", "BUNDL TECHNOLOGIES", "swiggyupi@axb",
"9876543210@ybl", "RAMESH KUMAR". display_payee() turns them into what a person would write, and says whether
the payee is a merchant or a person:

    "BUNDL TECHNOLOGIES PVT LTD" -> ("Swiggy", "merchant")       known legal-entity -> brand
    "swiggyupi@axb"              -> ("Swiggy", "merchant")       VPA handle prefix
    "M/S.TEST VENTURES"         -> ("Test Ventures", "merchant")
    "MR RAMESH KUMAR"            -> ("Ramesh Kumar", "person")
    "9876543210@ybl"             -> ("UPI •3210", "person")
    "paytmqr28100505@paytm"      -> ("Paytm QR merchant", "merchant")
"""
from __future__ import annotations

import re
from typing import Optional

# legal entity / handle prefix -> brand. Lower-case keys, matched whole-word on the name or as a VPA prefix.
BRANDS: dict[str, str] = {
    "bundl technologies": "Swiggy", "swiggy": "Swiggy", "instamart": "Swiggy Instamart", "zomato": "Zomato",
    "eternal": "Zomato", "blinkit": "Blinkit", "grofers": "Blinkit", "zepto": "Zepto", "kiranakart": "Zepto",
    "bigbasket": "BigBasket", "supermarket grocery supplies": "BigBasket", "dmart": "DMart", "avenue supermarts": "DMart",
    "jiomart": "JioMart", "reliance retail": "Reliance Retail", "amazon": "Amazon", "amazon pay": "Amazon Pay",
    "flipkart": "Flipkart", "myntra": "Myntra", "ajio": "AJIO", "meesho": "Meesho", "nykaa": "Nykaa",
    "ani technologies": "Ola", "olacabs": "Ola", "uber": "Uber", "rapido": "Rapido", "roppen": "Rapido",
    "irctc": "IRCTC", "redbus": "redBus", "abhibus": "AbhiBus", "makemytrip": "MakeMyTrip", "goibibo": "Goibibo",
    "confirm ticket": "ConfirmTkt", "confirmtkt": "ConfirmTkt", "ixigo": "ixigo", "indigo": "IndiGo",
    "interglobe aviation": "IndiGo", "bigtree entertainment": "BookMyShow", "bookmyshow": "BookMyShow",
    "netflix": "Netflix", "spotify": "Spotify", "hotstar": "JioHotstar", "jiohotstar": "JioHotstar",
    "google india digital": "Google Play", "google play": "Google Play", "google india": "Google",
    "youtube": "YouTube", "apple services": "Apple", "euronetgpay": "Google Pay recharge", "euronet": "Euronet",
    "billdesktez": "Google Pay bill payment", "billdesk": "BillDesk", "airtel": "Airtel", "bharti airtel": "Airtel",
    "jio": "Jio", "reliance jio": "Jio", "vodafone idea": "Vi", "bsnl": "BSNL", "tneb": "TNEB", "tangedco": "TNEB",
    "bescom": "BESCOM", "zerodha": "Zerodha", "groww": "Groww", "nextbillion": "Groww", "upstox": "Upstox",
    "cred": "CRED", "dreamplug": "CRED", "paytm": "Paytm", "phonepe": "PhonePe", "razorpay": "Razorpay",
    "lic": "LIC", "apollo pharmacy": "Apollo Pharmacy", "medplus": "MedPlus", "pharmeasy": "PharmEasy",
    "netmeds": "Netmeds", "tata 1mg": "Tata 1mg", "1mg": "Tata 1mg", "kfc": "KFC", "mcdonalds": "McDonald's",
    "dominos": "Domino's", "jubilant foodworks": "Domino's", "starbucks": "Starbucks", "zudio": "Zudio",
    "trent": "Trent", "decathlon": "Decathlon", "croma": "Croma", "lenskart": "Lenskart", "urban company": "Urban Company",
    "hpcl": "HPCL", "bpcl": "BPCL", "iocl": "Indian Oil", "indian oil": "Indian Oil", "shell": "Shell",
    "tasmac": "TASMAC", "cmrl": "Chennai Metro", "bmrcl": "Namma Metro", "dmrc": "Delhi Metro",
}
_BRAND_RX = re.compile(r"(?<![a-z0-9])(" + "|".join(sorted(map(re.escape, BRANDS), key=len, reverse=True)) + r")(?![a-z0-9])")

_LEGAL_SUFFIX = re.compile(
    r"[\s.,]+(?:p(?:vt|rivate)\.?\s*l(?:td|imited|imite|imit|imi|im|i)?\.?|ltd\.?|limited|limite|llp|l\s*l\s*p|"
    r"pvt|private|inc\.?)\s*$", re.I)
_HONORIFIC = re.compile(r"^(?:m/s\.?|ms\.?|mr\.?|mrs\.?|miss|dr\.?)\s+|^m/s\.?", re.I)
_BUSINESS_HINT = re.compile(
    r"\b(?:pvt|private|ltd|limited|llp|enterprises?|traders?|agenc(?:y|ies)|stores?|mart|supermarket|hotel|restaurant|cafe|"
    r"bakery|sweets|foods?|medicals?|pharmacy|hospital|clinic|fuels?|petro\w*|travels?|textiles?|silks?|services?|solutions|"
    r"technologies|ventures|industries|retail|shop|centre|center|bhavan|corporation|company|co|bank|trust|school|college|"
    r"academy|institute|electricals?|electronics|mobiles?|motors?|automobiles?|jewell?ers?|studio|labs?|diagnostics?)\b", re.I)
_QR_HANDLE = re.compile(r"^(?:paytmqr|q\d{6,}|bharatpe|gpay-\d|upi-?qr|mab\.|merchant|ombk\.|yespay\.)", re.I)
_KEEP_UPPER = re.compile(r"^(?:[A-Z]{1,3}|[A-Z]\d+|\d+[A-Z]*)$")      # KFC, HP, SBI, A2B, 70MM
_SMALL_WORDS = {"AND", "OF", "THE", "AT", "IN", "FOR", "ON", "TO", "BY", "SRI", "SREE", "NEW", "OLD", "BAR", "INN", "TEA", "SPA"}


def _title(s: str) -> str:
    words = []
    for w in s.split():
        if _KEEP_UPPER.match(w) and w.isupper() and w not in _SMALL_WORDS:
            words.append(w)
        elif w.isupper() or w.islower():
            words.append("-".join(p[:1].upper() + p[1:].lower() for p in w.split("-")))
        else:
            words.append(w)
    return " ".join(words)


def _brand(text: str) -> Optional[str]:
    m = _BRAND_RX.search(text.lower())
    return BRANDS[m.group(1)] if m else None


_KW = None


def _is_shop(text: str) -> bool:
    """Any category keyword (1,600+ shop/brand words, plurals, glued shop words) means a merchant."""
    global _KW
    if _KW is None:
        from .categorize import KeywordIndex, load_keywords
        kw = load_keywords()
        _KW = KeywordIndex(kw["debit"], tuple(kw.get("suffix_words", ())))
    t = re.sub(r"[^a-z0-9&' ]+", " ", text.lower())
    hit = _KW.match(t) or _KW.match_suffix(t) or _KW.match_vpa(t.replace(" ", "") + "@x")
    return bool(hit) and hit != "Transfer"


def _looks_like_person(name: str) -> bool:
    n = name.strip()
    if _BUSINESS_HINT.search(n) or re.search(r"\d", n) or _is_shop(n):
        return False
    return bool(re.fullmatch(r"[A-Za-z][A-Za-z.' ]{1,60}", n)) and 1 <= len(n.split()) <= 6


def display_payee(merchant: Optional[str], vpa: Optional[str]) -> tuple[Optional[str], str]:
    """Return (display name, 'merchant' | 'person' | 'unknown')."""
    if merchant and "@" not in merchant and re.fullmatch(r"[a-z0-9._\-]+", merchant.strip()) and re.search(r"[._\d]", merchant):
        vpa, merchant = merchant.strip() + "@", None        # a truncated UPI handle printed as the narration ("ramesh.kumar.c")
    if merchant:
        raw = re.sub(r"\s+", " ", merchant).strip(" .,-_/")
        if re.search(r"\b(?:deposit of cash|cash deposit)\b", raw, re.I):
            return "Cash deposit", "merchant"
        brand = _brand(raw) or (_brand(vpa.split("@")[0]) if vpa else None)
        if brand:
            return brand, "merchant"
        had_ms = bool(re.match(r"m/s", raw, re.I))
        name = _HONORIFIC.sub("", raw).strip(" .")
        for _ in range(2):
            name = _LEGAL_SUFFIX.sub("", name).strip(" .,")
        name = re.sub(r"\s+\d{2,}$", "", name).strip() or name        # trailing store/terminal numbers
        if not name:
            return None, "unknown"
        kind = "merchant" if had_ms or _BUSINESS_HINT.search(raw) else ("person" if _looks_like_person(name) else "merchant")
        return _title(name), kind
    if vpa:
        handle, _, psp = vpa.partition("@")
        if _QR_HANDLE.match(handle):
            label = "Paytm QR" if handle.lower().startswith("paytmqr") else "BharatPe" if handle.lower().startswith("bharatpe") else "UPI QR"
            return f"{label} merchant", "merchant"
        brand = _brand(re.sub(r"[^a-z0-9]", " ", handle.lower())) or next(
            (BRANDS[k] for k in sorted(BRANDS, key=len, reverse=True) if " " not in k and len(k) >= 4 and handle.lower().startswith(k)), None)
        if brand:
            return brand, "merchant"
        digits = re.sub(r"\D", "", handle)
        if len(digits) >= 10 and len(digits) >= len(handle) - 3:
            return f"UPI •{digits[-4:]}", "person"
        shown = re.sub(r"-\d+$", "", handle).lower() + ("@" + psp.lower() if psp else "")
        return shown, ("merchant" if _is_shop(handle) else "person")
    return None, "unknown"
