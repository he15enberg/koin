"""Per-bank parsers: exact templates (full match on normalised text) + sender matching.

A template either matches the whole SMS exactly or not at all, so a bank's known formats
are read with certainty; anything else falls through to the filter and generic extractor.
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field
from typing import Callable, Optional

from .models import TxnType

I = re.I
A = r"(?P<amt>\d[\d,]*(?:\.\d{1,3})?|\.\d{1,2})"
R = r"(?:Rs\.?|INR|₹)\s*\.?\s*"
BAL = r"(?P<bal>-?\d[\d,]*(?:\.\d{1,2})?)"


@dataclass
class Template:
    id: str
    pattern: str
    type: Optional[TxnType]                 # None -> decided in post()
    channel: Optional[str] = None
    post: Optional[Callable[[dict], dict]] = None
    is_card: bool = False
    regex: re.Pattern = field(init=False)

    def __post_init__(self):
        self.regex = re.compile(self.pattern, I)


@dataclass
class Bank:
    name: str
    sender_codes: tuple[str, ...]           # substrings of the DLT header core, e.g. "HDFCBK"
    templates: list[Template] = field(default_factory=list)

    def can_handle(self, core: str) -> bool:
        return any(code in core for code in self.sender_codes)


# ---- post-processing helpers ------------------------------------------------------------

def _upi_ref(g: dict, key: str = "narr") -> dict:
    m = re.search(r"UPI/(\d+)", g.get(key) or "")
    g["channel"] = "UPI" if m else g.get("channel")
    g["ref"] = m.group(1) if m else g.get("ref")
    return g


def _iob_sb(g: dict) -> dict:
    g["type"] = TxnType.EXPENSE if g["dir"].lower() == "debited" else TxnType.INCOME
    narr = g.get("narr") or ""
    m = re.search(r"UPI/(\d+)", narr)
    g["ref"], g["ref_partial"] = (m.group(1), True) if m else (None, False)   # IOB prints only 6 digits
    g["channel"] = "UPI" if m else ("ATM" if "ATM" in narr.upper() else None)
    inner = re.match(r"\s*[\[D]?\s*(.*?)\s*[\]Q]\s", narr + " ")  # "[APY-SI/MNT ] BRANCH" -> "APY-SI/MNT"
    if not m and inner and inner.group(1).strip():
        g["cp"] = inner.group(1).strip()          # charges, NEFT/IMPS narrations; the trailing text is the home branch
    return g


def _iob_payee(g: dict) -> dict:
    g["channel"] = "ATM" if "ATM" in (g.get("cp") or "").upper() else "UPI"
    return g


def _iob_upi_credit(g: dict) -> dict:
    m = re.match(r"(.+?)-([\w.\-]+[@!][\w]+)$", (g.get("cp") or "").strip())
    if m:
        g["cp"], g["vpa"] = m.group(1), m.group(2).replace("!", "@")
    return g


def _bob_transferred(g: dict) -> dict:
    g = _upi_ref(g)
    if not g.get("ref"):
        g["cp"] = g.get("narr")                   # e.g. DCCHG_-_ANNUALFE (card annual fee)
    return g


def _hdfc_deposit(g: dict) -> dict:
    narr = g.get("narr") or ""
    up = narr.upper()
    g["channel"] = "NEFT" if "NEFT" in up else ("SALARY" if "SALARY" in up or "STIPEND" in up else None)
    m = re.search(r"([A-Z][A-Z0-9 &.]+?(?:PRIVATE LIMITED|PVT LTD|LIMITED|LTD|LLP|TECHNOLOGIES|SOLUTIONS))", narr, I)
    g["cp"] = m.group(1).strip() if m else narr
    return g


def _empty_cp(g: dict) -> dict:
    if not (g.get("cp") or "").strip():
        g["cp"] = None
    return g


# ---- banks ------------------------------------------------------------------------------

HDFC = Bank("HDFC Bank", ("HDFCBK", "HDFCBN", "HDFC"), [
    Template("HDFC_UPI_SENT", r"Sent Rs\.? ?" + A + r" From HDFC Bank A/C [*xX]*(?P<acct>\d+) To (?P<cp>.+?) On (?P<date>\d{2}/\d{2}/\d{2}) Ref (?P<ref>\d+) Not You\?.*",
             TxnType.EXPENSE, "UPI"),
    Template("HDFC_UPI_CREDIT", r"Credit Alert! Rs\.? ?" + A + r" credited to HDFC Bank A/c X*(?P<acct>\d+) on (?P<date>\d{2}-\d{2}-\d{2}) from VPA (?P<vpa>\S+) \(UPI (?P<ref>\d+)\)",
             TxnType.INCOME, "UPI"),
    Template("HDFC_CARD_SPENT", r"Spent Rs\.? ?" + A + r" On HDFC Bank Card (?P<acct>\d+) At \.*(?P<cp>.+?)_? On (?P<date>\d{4}-\d{2}-\d{2}):(?P<time>[\d:]+)\.? ?Not You\?.*BLOCK (?P<card>P?CC|DC).*",
             TxnType.CREDIT, "CARD", is_card=True),
    Template("HDFC_ATM_WITHDRAWN", r"Withdrawn Rs\.? ?" + A + r" From HDFC Bank Card x?(?P<acct>\d+) At (?P<cp>.+?) On (?P<date>\d{4}-\d{2}-\d{2}):(?P<time>[\d:]+) Bal Rs\.? ?" + BAL + r" Not You\?.*",
             TxnType.EXPENSE, "ATM", is_card=True),
    Template("HDFC_IMPS_SENT", r"IMPS INR " + A + r" sent from HDFC Bank A/c X*(?P<acct>\d+) on (?P<date>\d{2}-\d{2}-\d{2}) To A/c x*(?P<to>\d+) Ref-? ?(?P<ref>\d+) Not you\?.*",
             TxnType.EXPENSE, "IMPS"),
    Template("HDFC_DEPOSIT", r"Update! INR " + A + r" deposited in HDFC Bank A/c X*(?P<acct>\d+) on (?P<date>\d{2}-[A-Z]{3}-\d{2}) for (?P<narr>.+?)\.? ?Avl bal:? INR " + BAL + r"\..*",
             TxnType.INCOME, None, post=_hdfc_deposit),
    Template("HDFC_UPI_REVERSED", r"HDFC Bank ?: Your UPI transaction of " + A + r" has been reversed in your account due to technical problem \(UPI Ref no\.? (?P<ref>\d+)\)",
             TxnType.INCOME, "UPI"),
    Template("HDFC_NEFT_DEDUCTED", r"Amt Deducted! Rs\.? ?" + A + r" from your HDFC Bank A/c X*(?P<acct>\d+) for NEFT transaction via HDFC Bank Online Banking.*",
             TxnType.EXPENSE, "NEFT"),
    Template("HDFC_PAID_CC_BILL", r"Alert! Paid Rs\.? ?" + A + r" For: (?P<cp>Credit Card payment) From HDFC Bank A/c X*(?P<acct>\d+) Via Online Banking\.?",
             TxnType.EXPENSE, "NETBANKING"),
    Template("HDFC_CC_PAYMENT_CREDITED", r"HDFC Bank Cardmember, Payment of Rs\.? ?" + A + r" was credited to your card ending (?P<acct>\d+) on (?P<date>\d{2}/[A-Z]{3}/\d{4})\.?",
             TxnType.INCOME, "CARD", is_card=True),
    Template("HDFC_CC_PAYMENT_RECEIVED", r"DEAR HDFCBANK CARDMEMBER, PAYMENT OF Rs\.? ?" + A + r" RECEIVED TOWARDS YOUR CREDIT CARD ENDING WITH (?P<acct>\d+) ON (?P<date>\d{1,2}-\d{1,2}-\d{4})\.? ?YOUR AVAILABLE LIMIT IS RS\.? ?(?P<lim>[\d,.]+)",
             TxnType.INCOME, "CARD", is_card=True),
])

IOB = Bank("Indian Overseas Bank", ("IOBCHN", "IOBBNK", "IOBANK", "IOB"), [
    Template("IOB_SB_DRCR", r"Rs\. ?" + A + r" (?P<dir>Debited|Credited) (?:to|from) SB-x*(?P<acct>\d+) AcBal: ?" + BAL + r" CLRBal: ?(?P<clr>-?[\d,.]+) (?P<narr>.*?) ?on (?P<date>\d{2}-\d{2}-\d{4}) (?P<time>\d{2}:\d{2}:\d{2})\.IOB\b.*",
             None, None, post=_iob_sb),
    Template("IOB_PAYEE_DEBIT", r"Your a/c X*(?P<acct>\d+) debited for payee (?P<cp>.+?) for Rs\. ?" + A + r" on (?P<date>\d{4}-\d{2}-\d{2}), ref (?P<ref>\d+)\. ?If not you.*",
             TxnType.EXPENSE, None, post=_iob_payee),
    Template("IOB_UPI_CREDITED", r"Your a/c no\. X*(?P<acct>\d+) is credited by Rs\. ?" + A + r" on (?P<date>\d{4}-\d{2}-\d{2}) (?P<time>\d{2}(?::\d{2}:\d{2})?)[.\d]*, from (?P<cp>.+?)\(UPI Ref no (?P<ref>\d+)\)\..*-IOB",
             TxnType.INCOME, "UPI", post=_iob_upi_credit),
    Template("IOB_NETBANKING", r"You have done a (?P<cp>Transaction|Tax/Bill payment) (?:from|through) (?:your )?IOB internet banking on (?P<date>\d{2}/\d{2}/\d{4}) for Rs\. ?" + A + r" from A/c no ?: ?\d*x*(?P<acct>\d+)\..*",
             TxnType.EXPENSE, "NETBANKING"),
    Template("IOB_DEBITED_TOWARDS", r"Your account has been debited towards X*(?P<acct>\d+) for Rs\. ?" + A + r" on (?P<date>\d{2}/\d{2}/\d{4})\..*-IOB",
             TxnType.EXPENSE, None),
    Template("IOB_IMPS_CREDITED", r"Dear Customer, Your A/C:X*(?P<acct>\d+) is credited by Rs\. ?" + A + r" on (?P<date>\d{2}/\d{2}/\d{4}) from a/c X*(?P<cp>\d+) \(IMPS Ref id:(?P<ref>\d+)\).*",
             TxnType.INCOME, "IMPS"),
    Template("IOB_UPI_LITE_TOPUP", r"Dear Customer, UPI LITE has been enabled on \w+ for a/c no\.X*(?P<acct>\d+) with successful top-up of Rs\. ?" + A + r" on (?P<date>\d{4}-\d{2}-\d{2}), Ref No (?P<ref>\d+)-IOB\.",
             TxnType.TRANSFER, "UPI_LITE"),
])

BOB = Bank("Bank of Baroda", ("BOBTXN", "BOBSMS", "BOBUPI", "BARODA", "BOB"), [
    Template("BOB_TRANSFERRED", r"Rs\.? ?" + A + r" transferred from A/c \.*X*(?P<acct>\d+) to:(?P<narr>.+?)\. Total Bal:Rs\.? ?" + BAL + r"(?:CR|DR)\. Avlbl Amt:Rs\.? ?(?P<avl>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\) - Bank of Baroda",
             TxnType.EXPENSE, None, post=_bob_transferred),
    Template("BOB_CREDITED_THRU", r"Rs\.? ?" + A + r" Credited to A/c \.*X*(?P<acct>\d+) thru (?P<narr>\S+?) by (?P<cp>.+?)\. Total Bal:Rs\.? ?" + BAL + r"(?:CR|DR)\. Avlbl Amt:Rs\.? ?(?P<avl>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\) - Bank of Baroda",
             TxnType.INCOME, None, post=_upi_ref),
    Template("BOB_CREDITED_FROM", r"Rs\.? ?" + A + r" Credited to A/c \.*(?P<acct>\d+) from:(?P<cp>\S+?)\. Total Bal:Rs\.? ?" + BAL + r"CR\. Avlbl Amt:Rs\.? ?(?P<avl>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\) - Bank of Baroda",
             TxnType.INCOME, None),
    Template("BOB_DEBITED_CREDITED_TO", r"Rs\.? ?" + A + r" debited from A/C X*(?P<acct>\d+) and credited to (?P<vpa>\S+?) UPI Ref:? ?(?P<ref>\d+)\.? Not you\?.*",
             TxnType.EXPENSE, "UPI"),
    Template("BOB_DR_CR", r"Rs\.? ?" + A + r" Dr\. from A/C X*(?P<acct>\d+) and Cr\. to (?P<vpa>\S+?)\.? Ref:? ?(?P<ref>\d+)\. AvlBal: ?Rs\.? ?" + BAL + r"\((?P<date>[\d:]+) (?P<time>[\d:]+)\)\. Not you\?.*",
             TxnType.EXPENSE, "UPI"),
    Template("BOB_DEBITED_TRF", r"Rs\.? ?" + A + r" debited from A/C X*(?P<acct>\d+) and trf to (?P<vpa>\S+?)\.? Ref:? ?(?P<ref>\d+)\. Avl Bal: ?(?:Rs\.? ?)?" + BAL + r"\.? Not you\?.*",
             TxnType.EXPENSE, "UPI"),
    Template("BOB_UPI_CREDITED", r"Dear BOB UPI User[,:] your account is credited (?:with )?(?:(?:INR|Rs\.?) ?)?" + A + r" on (?:Date )?(?P<date>\d{4}-\d{2}-\d{2}|\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+(?: [AP]M)?) by UPI Ref No (?P<ref>\d+)(?:;? ?AvlBal: ?(?:Rs\.? ?)?" + BAL + r")? - BOB",
             TxnType.INCOME, "UPI"),
    Template("BOB_ATM_WITHDRAWN", r"Rs\.? ?" + A + r" withdrawn from A/c \.*(?P<acct>\d+) at (?P<cp>ATM TID \S+) Ref\.(?P<ref>\d+) Avlbl Amt:Rs\.? ?" + BAL + r"\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\).*",
             TxnType.EXPENSE, "ATM"),
])

SBI = Bank("State Bank of India", ("SBIUPI", "SBIINB", "SBIBNK", "SBIBK", "SBICRD", "ATMSBI", "SBIPSG", "SBYONO", "CBSSBI", "SBI"), [
    Template("SBI_UPI_DEBIT", r"Dear UPI user A/C X*(?P<acct>\d+) debited by " + A + r" on date (?P<date>\d{2}[A-Za-z]{3}\d{2}) trf to (?P<cp>.+?) Refno (?P<ref>\d+)\.? ?If not u\?.*",
             TxnType.EXPENSE, "UPI"),
    Template("SBI_UPI_CREDIT", r"Dear SBI User, your A/c X*(?P<acct>\d+)-credited by Rs\.? ?" + A + r" on (?P<date>\d{2}[A-Za-z]{3}\d{2}) transfer from (?P<cp>.+?) Ref No (?P<ref>\d+) -SBI",
             TxnType.INCOME, "UPI"),
    Template("SBI_UPI_CREDIT2", r"Dear SBI UPI User, ur A/c ?X*(?P<acct>\d+) credited by Rs\.? ?" + A + r" on (?P<date>\d{2}[A-Za-z]{3}\d{2}) by (?P<cp>.*?) ?\(Ref no (?P<ref>\d+)\)",
             TxnType.INCOME, "UPI", post=_empty_cp),
    Template("SBI_ATM_WITHDRAWN", r"Dear SBI Customer, Rs\.? ?" + A + r" withdrawn at (?P<cp>\w+ ATM \S+) from A/c ?X*(?P<acct>\d+) on (?P<date>\d{2}[A-Za-z]{3}\d{2}) Transaction Number (?P<ref>\d+)\. Available Balance Rs\.? ?" + BAL + r"\..*",
             TxnType.EXPENSE, "ATM"),
    Template("SBI_UPI_CREDIT_NARR", r"Your A/C X*(?P<acct>\d+) has credit for (?P<narr>UPI/\w+/(?P<ref>\d+)/\S*) of Rs\.? ?" + A + r" on (?P<date>\d{2}/\d{2}/\d{2})\. Avl Bal Rs\.? ?" + BAL + r"\.?-SBI",
             TxnType.INCOME, "UPI"),
    Template("SBI_CASH_DEPOSIT", r"Your A/C X*(?P<acct>\d+) Credited INR " + A + r" on (?P<date>\d{2}/\d{2}/\d{2}) -(?P<cp>Deposit of Cash at \S+ CDM)\. Avl Bal INR " + BAL + r"-SBI",
             TxnType.INCOME, "CASH"),
    Template("SBI_SBCOLLECT", r"Dear Customer, SBCollect Txn (?P<ref>\w+) dtd (?P<date>\d{6}) Rs\.? ?" + A + r" for (?P<cp>.+?) is successful\. -SBI",
             TxnType.EXPENSE, "NETBANKING"),
])

# Banks with no dedicated templates yet: handled by the generic extractor.
GENERIC_BANKS = [
    Bank("Axis Bank", ("AXISBK", "AXISBN", "AXISB", "AXISMR")),
    Bank("ICICI Bank", ("ICICIB", "ICICIT", "ICICI")),
    Bank("Kotak Bank", ("KOTAKB", "KOTAKM", "KOTAK", "KBANKT")),
    Bank("Canara Bank", ("CANBNK", "CANARA", "CNRBNK")),
    Bank("Punjab National Bank", ("PUNBNK", "PNBSMS", "PNBBNK", "PNB")),
    Bank("Union Bank of India", ("UNIONB", "UBOI", "UBIBNK")),
    Bank("Yes Bank", ("YESBNK", "YESBK")),
    Bank("IDFC First Bank", ("IDFCFB", "IDFCBK", "IDFC")),
    Bank("IndusInd Bank", ("INDUSB", "INDUSL")),
    Bank("Federal Bank", ("FEDBNK", "FEDFIB")),
    Bank("Indian Bank", ("INDBNK", "INDIAN")),
    Bank("Central Bank of India", ("CBOI", "CENTBK")),
    Bank("Bank of India", ("BOIIND", "BOITXN")),
    Bank("Paytm Payments Bank", ("PAYTMB", "PYTMBK", "PAYTM")),
    Bank("Airtel Payments Bank", ("AIRBNK", "AIRTEL")),
    Bank("AU Small Finance Bank", ("AUBANK", "AUSFB")),
    Bank("South Indian Bank", ("SIBSMS", "SIBANK")),
    Bank("Karur Vysya Bank", ("KVBANK",)),
    Bank("City Union Bank", ("CUBANK",)),
    Bank("Tamilnad Mercantile Bank", ("TMBANK", "TMBNET")),
    Bank("UCO Bank", ("UCOBNK",)),
    Bank("IDBI Bank", ("IDBIBK",)),
    Bank("RBL Bank", ("RBLBNK",)),
]

# Order matters only for overlapping codes: specific before broad ("IOBCHN" before "IOB"; "SBI" last among SBI codes).
REGISTRY: list[Bank] = [HDFC, IOB, BOB, SBI, *GENERIC_BANKS]
ADVISORY_SENDERS = ("RBISAY", "RBIBNK", "RBI")
# Group companies of banks (insurers, brokers, AMCs) share the brand prefix but are NOT bank accounts.
# Their premium receipts must not be booked as income, nor their debit notices as a second expense.
NON_BANK_SENDERS = re.compile(
    r"^(?:HDFC(?:LI|LIF|LF|ER|ERG|ERGO|SE|SEC|MF|AMC|PEN)|SBI(?:LIF|LIFE|MF|GEN|GI|CAP|SEC)|KOTAK(?:S|L|LI|MF|SEC|GI)|"
    r"ICICI(?:L|LO|LOM|P|PRU|PR|S|SEC|MF|DR)|AXIS(?:MF|SEC|MAX)|TATA(?:AIA|AIG|MF)|BAJAJ(?:AL|AZ|FN)|LIC(?:IND|HFL)?)$")
