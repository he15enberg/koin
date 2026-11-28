"""Engine outputs the app relies on: stable ids, payee names, account bank fix, balances, bills (synthetic SMS)."""
from decimal import Decimal

import pytest

from koin import Sms, parse
from koin.accounts import balance_snapshots, latest_balances, resolve_account_banks
from koin.dedupe import dedupe
from koin.payee import display_payee

T0 = 1_760_000_000_000   # 2025-10-09


# --- 14. stable transaction id ---
def test_txn_id_is_stable_and_unique():
    body = "Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY On 09/10/25 Ref 612345678901"
    a = parse(Sms(body, "VM-HDFCBK-S", T0)).transaction
    b = parse(Sms(body, "AD-HDFCBK-T", T0)).transaction            # same SMS re-scanned, other DLT prefix
    c = parse(Sms(body, "VM-HDFCBK-S", T0 + 60_000)).transaction   # a genuinely new SMS
    assert a.txn_id == b.txn_id and a.txn_id != c.txn_id and len(a.txn_id) == 16


def test_duplicate_points_to_kept_transaction():
    sb = parse(Sms("Rs.2750.00 Debited to SB-xxx4455 AcBal:8.25 CLRBal: 8.25 [UPI/612300 ] TEST BRANCH on 09-10-2025 10:39:03.IOB.", "VM-IOBCHN-S", T0)).transaction
    py = parse(Sms("Your a/c XXXXX55 debited for payee TEST SHOP for Rs. 2750.00 on 2025-10-09, ref 612300000001.If not you, report to your bank immediately-IOB.", "VA-IOBCHN-S", T0 + 20_000)).transaction
    d = dedupe([sb, py])
    (dropped, why), = d.duplicates
    assert why == "iob_pair" and dropped.duplicate_of == d.kept[0].txn_id


# --- 13. account bank attribution ---
def test_upi_app_sms_moves_to_the_accounts_real_bank():
    hdfc = parse(Sms("Sent Rs.100.00 From HDFC Bank A/C *5555 To SHOP On 09/10/25 Ref 612300000010", "VM-HDFCBK-S", T0)).transaction
    sbi_upi = parse(Sms("Dear UPI user A/C X5555 debited by 20.0 on date 09Oct25 trf to TEST STORE Refno 612300000011. If not u? call 1800111109. -SBI", "JD-SBIUPI-S", T0)).transaction
    sbi_own = parse(Sms("Dear UPI user A/C X7777 debited by 30.0 on date 09Oct25 trf to TEST STORE Refno 612300000012. If not u? call 1800111109. -SBI", "JD-SBIUPI-S", T0)).transaction
    assert resolve_account_banks([hdfc, sbi_upi, sbi_own]) == 1
    assert (sbi_upi.bank_name, sbi_upi.reported_bank) == ("HDFC Bank", "State Bank of India")
    assert sbi_own.bank_name == "State Bank of India" and sbi_own.reported_bank is None


# --- 12. balance snapshots ---
def test_balance_snapshots_from_transactions_and_balance_sms():
    t = parse(Sms("Rs.500.00 debited from A/c XX1234 on 09-10-25 to VPA shop@okaxis. Avl Bal Rs.9,500.00", "VM-KOTAKB-S", T0)).transaction
    r = parse(Sms("Dear Customer, the available balance in your A/c XX1234 is Rs.9,000.00 as on 10-10-25.", "VM-KOTAKB-S", T0 + 86_400_000))
    assert r.transaction is None and r.balance and r.balance.balance == Decimal("9000.00") and r.balance.account_last4 == "1234"
    snaps = balance_snapshots([t], [r.balance])
    assert [s.source for s in snaps] == ["transaction", "balance_sms"]
    assert latest_balances(snaps)[(r.balance.bank_name, "1234")].balance == Decimal("9000.00")


# --- 11. bills ---
BILLS = [
    ("VM-HDFCBK-S", "Amount Due Rs.2500 on HDFC Bank Credit Card 4455. Pay instantly by 20/OCT/2025 via PayZapp > Bill Pay",
     ("credit_card", "HDFC Bank Credit Card", "2500", None, "2025-10-20", "4455")),
    ("VM-ICICIT-S", "ICICI Bank Credit Card XX1005 Statement is sent to you. Total of Rs 5,227.02 or minimum of Rs 270.00 is due by 30-OCT-25.",
     ("credit_card", "ICICI Bank Credit Card", "5227.02", "270.00", "2025-10-30", "1005")),
    ("VM-ZYPEIN-S", "Dear customer, your Zype EMI of Rs.941 is due on 05 November 2025 - Zype",
     ("loan", "Zype", "941", None, "2025-11-05", None)),
    ("VM-AIRTEL-S", "Reminder: AIRTEL POSTPAID bill of Rs.599/- is due on 15-OCT-25. Ignore if already paid.",
     ("telecom", None, "599", None, "2025-10-15", None)),
]


@pytest.mark.parametrize("sender,body,exp", BILLS, ids=[b[2][1] or b[2][0] for b in BILLS])
def test_bill_due_is_read_not_booked(sender, body, exp):
    r = parse(Sms(body, sender, T0))
    assert r.transaction is None and r.rejected.reason == "reminder_due"
    b = r.bill
    kind, biller, amt, mn, due, last4 = exp
    assert b.kind == kind and b.amount_due == Decimal(amt) and b.due_date == due and b.account_last4 == last4
    assert (b.min_due == Decimal(mn)) if mn else b.min_due is None
    if biller:
        assert b.biller == biller


def test_kyc_due_is_not_a_bill_and_same_bill_has_same_id():
    assert parse(Sms("Dear Customer, your account is due for Re-KYC on 27-10-2025. Visit nearest branch.", "VM-IOBCHN-S", T0)).bill is None
    body = BILLS[0][1]
    assert parse(Sms(body, "VM-HDFCBK-S", T0)).bill.bill_id == parse(Sms(body, "VM-HDFCBK-S", T0 + 3_600_000)).bill.bill_id


# --- 10. payee display names ---
PAYEES = [
    (("BUNDL TECHNOLOGIES PVT LTD", None), ("Swiggy", "merchant")),
    ((None, "swiggyupi@axb"), ("Swiggy", "merchant")),
    (("M/S.TEST VENTURES PRIVATE LIMITE", None), ("Test Ventures", "merchant")),
    (("MR RAMESH KUMAR", None), ("Ramesh Kumar", "person")),
    ((None, "9876543210@ybl"), ("UPI •3210", "person")),
    ((None, "paytmqr28100505@paytm"), ("Paytm QR merchant", "merchant")),
    (("SRI LAKSHMI BAKERY", None), ("Sri Lakshmi Bakery", "merchant")),
    (("XYZ CORPORATION", None), ("XYZ Corporation", "merchant")),
    (("ANNAI FRESH", None), ("Annai Fresh", "merchant")),          # a category keyword means a shop
    (("ramesh.kumar.c", None), ("ramesh.kumar.c", "person")),      # truncated UPI handle in the narration
    ((None, "ramesh.k-2@okaxis"), ("ramesh.k@okaxis", "person")),
    (("Deposit of Cash at S1AB000000123 C", None), ("Cash deposit", "merchant")),
    ((None, None), (None, "unknown")),
]


@pytest.mark.parametrize("args,exp", PAYEES, ids=[str(a[0] or a[1]) for a, _ in PAYEES])
def test_payee_display(args, exp):
    assert display_payee(*args) == exp


def test_parse_fills_payee():
    t = parse(Sms("Sent Rs.250.00 From HDFC Bank A/C *1234 To BUNDL TECHNOLOGIES PVT LTD On 09/10/25 Ref 612345678901", "VM-HDFCBK-S", T0)).transaction
    assert (t.payee, t.payee_type) == ("Swiggy", "merchant")
