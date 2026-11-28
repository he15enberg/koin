"""Data model. Mirrors the shape of PennyWise's ParsedTransaction, plus fields it lacks
(vpa, txn_date, channel, template, confidence)."""
from __future__ import annotations

from dataclasses import dataclass, field, asdict
from decimal import Decimal
from enum import Enum
from typing import Optional


class TxnType(str, Enum):
    INCOME = "INCOME"          # money in
    EXPENSE = "EXPENSE"        # money out of a bank account
    CREDIT = "CREDIT"          # spend on a credit card (liability grows)
    TRANSFER = "TRANSFER"      # between the user's own accounts / wallets
    INVESTMENT = "INVESTMENT"  # SIP, broker, mutual fund


@dataclass
class Sms:
    body: str
    sender: str
    timestamp_ms: int = 0
    sms_id: Optional[str] = None


@dataclass
class ParsedTransaction:
    amount: Decimal
    type: TxnType
    bank_name: str
    sender: str
    sms_body: str
    timestamp_ms: int
    merchant: Optional[str] = None
    vpa: Optional[str] = None
    reference: Optional[str] = None
    ref_partial: bool = False          # bank printed only a prefix of the reference
    account_last4: Optional[str] = None
    to_account: Optional[str] = None
    balance: Optional[Decimal] = None
    available: Optional[Decimal] = None
    credit_limit: Optional[Decimal] = None  # AVAILABLE card limit, never mixed with balance
    is_from_card: bool = False
    currency: str = "INR"
    channel: Optional[str] = None      # UPI, CARD, ATM, NEFT, IMPS, NETBANKING, CASH, UPI_LITE
    txn_date: Optional[str] = None     # ISO date/datetime read from the SMS text
    date_source: str = "body"          # body | sms_timestamp
    template: Optional[str] = None     # which pattern produced it ("GENERIC" for fallback)
    confidence: float = 1.0            # 1.0 template match; <1.0 generic fallback
    category: Optional[str] = None
    sms_id: Optional[str] = None
    direction: Optional[str] = None    # "debit" (money out) | "credit" (money in); fixed at parse time, kept when linked as TRANSFER
    txn_id: Optional[str] = None       # stable id of the source SMS (sender core | body | time): re-scanning gives the same id
    payee: Optional[str] = None        # clean display name ("Swiggy", "Ramesh Kumar", "UPI •1234")
    payee_type: Optional[str] = None   # "merchant" | "person" | "unknown"
    reported_bank: Optional[str] = None  # set when the SMS came from another bank's UPI app (SBI UPI about an HDFC account)
    duplicate_of: Optional[str] = None   # on a dropped duplicate: txn_id of the transaction it was merged into

    def __post_init__(self):
        if self.direction is None:
            self.direction = "credit" if self.type == TxnType.INCOME else "debit"

    def to_dict(self) -> dict:
        d = asdict(self)
        d["type"] = self.type.value
        for k in ("amount", "balance", "available", "credit_limit"):
            if d[k] is not None:
                d[k] = str(d[k])
        return d


@dataclass
class Rejected:
    """An SMS that is deliberately not a transaction (or could not be read)."""
    reason: str                        # otp, promo, failed, reminder_due, collect_request, ...
    sender: str
    sms_body: str
    sms_id: Optional[str] = None
    bank_name: Optional[str] = None

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass
class BillDue:
    """A bill / due reminder read from SMS (not a transaction: nothing has moved yet)."""
    kind: str                          # credit_card | loan | utility | telecom | insurance | other
    biller: str
    amount_due: Optional[Decimal]
    due_date: Optional[str]            # ISO date
    sender: str
    sms_body: str
    timestamp_ms: int = 0
    min_due: Optional[Decimal] = None
    account_last4: Optional[str] = None
    currency: str = "INR"
    sms_id: Optional[str] = None
    bill_id: Optional[str] = None      # same bill reminded twice -> same id

    def to_dict(self) -> dict:
        d = asdict(self)
        for k in ("amount_due", "min_due"):
            if d[k] is not None:
                d[k] = str(d[k])
        return d


@dataclass
class BalanceSnapshot:
    """Account balance as reported by an SMS at a point in time."""
    bank_name: str
    account_last4: Optional[str]
    as_of: Optional[str]               # ISO datetime (SMS time, else date printed in the SMS)
    balance: Optional[Decimal] = None
    available: Optional[Decimal] = None
    credit_limit: Optional[Decimal] = None   # available card limit
    source: str = "transaction"        # transaction | balance_sms
    sms_id: Optional[str] = None
    txn_id: Optional[str] = None

    def to_dict(self) -> dict:
        d = asdict(self)
        for k in ("balance", "available", "credit_limit"):
            if d[k] is not None:
                d[k] = str(d[k])
        return d


@dataclass
class ParseResult:
    transaction: Optional[ParsedTransaction] = None
    rejected: Optional[Rejected] = None
    bill: Optional[BillDue] = None             # set on a rejected bill-due SMS
    balance: Optional[BalanceSnapshot] = None  # set on a rejected balance-only SMS
    extras: dict = field(default_factory=dict)

    @property
    def is_transaction(self) -> bool:
        return self.transaction is not None
