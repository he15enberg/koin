"""Debit/credit category keywords (koin/keywords.json)."""
import json
import re

import pytest

from koin import Sms, TxnType, parse
from koin.categorize import KEYWORDS_FILE, Categorizer, normalize_merchant
from koin.dedupe import dedupe

C = Categorizer()
DEBIT = ["Bills", "EMI", "Entertainment", "Food & Drinks", "Fuel", "Groceries", "Health", "Investment", "Other", "Shopping", "Transfer", "Travel"]
CREDIT = ["Rewards", "Refund", "Interest", "Credit", "A/C Transfer", "Loan", "Business", "Bill Payment", "Bank Deposit", "Recharge",
          "Investment", "Salary", "Reimbursement"]


def cat(body, sender="VM-HDFCBK-S"):
    t = parse(Sms(body, sender, 0)).transaction
    assert t is not None, body
    return C.categorize(t)


def test_category_lists_match_the_product_spec():
    assert sorted(C.categories["debit"]) == sorted(DEBIT)
    assert sorted(C.categories["credit"]) == sorted(CREDIT)


def test_no_keyword_in_two_categories_of_the_same_side():
    d = json.loads(KEYWORDS_FILE.read_text(encoding="utf-8"))
    for side in ("debit", "credit"):
        seen = {}
        for c, kws in d[side].items():
            for k in kws:
                k = normalize_merchant(k)
                assert seen.setdefault(k, c) == c, f"{side}: '{k}' in {seen[k]} and {c}"


DEBITS = [
    ("Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 612345678901", "Food & Drinks"),
    ("Sent Rs.450.00 From HDFC Bank A/C *1234 To SWIGGY INSTAMART On 12/10/26 Ref 612345678902", "Groceries"),   # longest wins
    ("Sent Rs.900.00 From HDFC Bank A/C *1234 To CITY CLINICS AND HOSPITALS On 12/10/26 Ref 612345678903", "Health"),  # plural
    ("Sent Rs.800.00 From HDFC Bank A/C *1234 To HP PETROL PUMP On 12/10/26 Ref 612345678904", "Fuel"),
    ("Sent Rs.300.00 From HDFC Bank A/C *1234 To TASMAC SHOP NO 1234 On 12/10/26 Ref 612345678905", "Food & Drinks"),
    ("Sent Rs.1500.00 From HDFC Bank A/C *1234 To ABHIBUS On 12/10/26 Ref 612345678906", "Travel"),
    ("Sent Rs.3588.00 From HDFC Bank A/C *1234 To ZUDIO CITY CENTRE MALL On 12/10/26 Ref 612345678907", "Shopping"),
    ("Sent Rs.649.00 From HDFC Bank A/C *1234 To NETFLIX On 12/10/26 Ref 612345678908", "Entertainment"),
    ("Sent Rs.999.00 From HDFC Bank A/C *1234 To AMAZON PRIME On 12/10/26 Ref 612345678909", "Entertainment"),
    ("Sent Rs.1999.00 From HDFC Bank A/C *1234 To AMAZON On 12/10/26 Ref 612345678910", "Shopping"),
    ("Sent Rs.1200.00 From HDFC Bank A/C *1234 To TNEB On 12/10/26 Ref 612345678911", "Bills"),
    ("Sent Rs.5000.00 From HDFC Bank A/C *1234 To BAJAJ FINANCE LTD On 12/10/26 Ref 612345678912", "EMI"),
    ("Sent Rs.2000.00 From HDFC Bank A/C *1234 To ZERODHA BROKING On 12/10/26 Ref 612345678913", "Investment"),
    ("Sent Rs.700.00 From HDFC Bank A/C *1234 To RAMESH KUMAR On 12/10/26 Ref 612345678914", "Transfer"),           # a person
    ("Sent Rs.120.00 From HDFC Bank A/C *1234 To VPA swiggyupi@axb On 12/10/26 Ref 612345678915", "Food & Drinks"),  # VPA prefix
    ("Sent Rs.65.00 From HDFC Bank A/C *1234 To M/S XYZ QWERTY On 12/10/26 Ref 612345678916", "Other"),
]


@pytest.mark.parametrize("body,expected", DEBITS, ids=[d[1] + ":" + d[0][36:60] for d in DEBITS])
def test_debit_categories(body, expected):
    assert cat(body) == expected


CREDITS = [
    ("Update! INR 50,000.00 deposited in HDFC Bank A/c XX1234 on 30-JAN-26 for A2AINT01-TEST CORP PRIVATE LIMITED-Salary-Salary Jan 26."
     "Avl bal INR 50,016.88. Cheque deposits in A/C are subject to clearing", "Salary"),
    ("Rs.499.00 refunded to your HDFC Bank A/c XX5566 on 14-11-26 by AMAZON. Ref 631833333333", "Refund"),
    ("Your A/c XX1234 credited by Rs.50.00 on 05-11-26 as cashback for Airtel bill payment. -SBI", "Rewards"),
    ("Rs.312.00 credited to A/c XX1234 on 31-03-26 towards SB Interest. Avl Bal Rs.10,312.00", "Interest"),
    ("Rs.25,000.00 credited to A/c XX1234 on 05-11-26 towards loan disbursal from KREDITBEE. Ref 123456789012", "Loan"),
    ("Rs.10,000.00 credited to A/c XX1234 on 05-11-26 by RAZORPAY SETTLEMENT. Ref 123456789013", "Business"),
    ("Rs.15,000.00 credited to A/c XX1234 on 05-11-26 by MF REDEMPTION. Ref 123456789014", "Investment"),
    ("Rs.5,000.00 credited to A/c XX1234 on 05-11-26 by cash deposit at CDM. Avl Bal Rs.9,000.00", "Bank Deposit"),
    ("Rs.2,500.00 credited to A/c XX1234 on 05-11-26 towards expense reimbursement. Ref 123456789015", "Reimbursement"),
    ("Rs.700.00 credited to A/c XX1234 on 05-11-26 from VPA ramesh.k@okaxis (UPI 631866666666)", "Credit"),
]


@pytest.mark.parametrize("body,expected", CREDITS, ids=[c[1] for c in CREDITS])
def test_credit_categories(body, expected):
    assert cat(body) == expected


def test_categories_never_cross_sides():
    for body, _ in DEBITS:
        assert cat(body) in DEBIT
    for body, _ in CREDITS:
        assert cat(body) in CREDIT


def test_self_transfer_sides():
    out = parse(Sms("Sent Rs.5000.00 From HDFC Bank A/C *1234 To TEST NAME On 12/10/26 Ref 612345678920", "VM-HDFCBK-S", 1_760_000_000_000)).transaction
    inc = parse(Sms("Rs.5000.00 credited to A/c XX9876 on 12-10-26 by TEST NAME. UPI Ref 612345678920", "VM-SBIINB-S", 1_760_000_060_000)).transaction
    d = dedupe([out, inc])
    assert out.type == inc.type == TxnType.TRANSFER
    assert (out.direction, C.categorize(out)) == ("debit", "Transfer")
    assert (inc.direction, C.categorize(inc)) == ("credit", "A/C Transfer")
