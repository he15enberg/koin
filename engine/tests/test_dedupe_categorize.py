from decimal import Decimal

from koin.categorize import Categorizer, Rule
from koin.dedupe import dedupe
from koin.engine import parse
from koin.models import Sms, TxnType

T0 = 1_760_000_000_000  # epoch ms


def txn(body, sender, ts):
    r = parse(Sms(body, sender, ts))
    assert r.transaction, body
    return r.transaction


def test_footer_change_is_same_payment():
    a = txn("Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 612345678901 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808", "VM-HDFCBK-S", T0)
    b = txn("Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 612345678901 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808 -HDFC Bank", "AD-HDFCBK-S", T0 + 30_000)
    d = dedupe([a, b])
    assert len(d.kept) == 1 and d.duplicates[0][1] == "same_reference"


def test_two_identical_coffees_hours_apart_both_kept():
    a = txn("Rs.50.00 debited from A/c XX1234 at TEST CAFE on 12-10-26.", "VM-UCOBNK-S", T0)
    b = txn("Rs.50.00 debited from A/c XX1234 at TEST CAFE on 12-10-26.", "VM-UCOBNK-S", T0 + 3 * 3600_000)
    assert len(dedupe([a, b]).kept) == 2


def test_iob_double_sms_merged_with_balance_and_full_ref():
    sb = txn("Rs.2750.00 Debited to SB-xxx4455 AcBal:8.25 CLRBal: 8.25 [UPI/612300 ] TEST BRANCH on 10-01-2026 10:39:03.IOB.", "VM-IOBCHN-S", T0)
    py = txn("Your a/c XXXXX55 debited for payee HDFC ATM for Rs. 2750.00 on 2026-01-10, ref 612300000001.If not you, report to your bank immediately-IOB.", "VA-IOBCHN-S", T0 + 20_000)
    for order in ([sb, py], [py, sb]):
        d = dedupe([t for t in order])
        assert len(d.kept) == 1
        k = d.kept[0]
        assert k.reference == "612300000001" and k.balance == Decimal("8.25")


def test_bob_double_sms_merged():
    a = txn("Rs 60.00 debited from A/C XXXXXX4321 and credited to shop@pty UPI Ref:612300000002. Not you? Call 18005700 -BOB", "VM-BOBSMS-S", T0)
    b = txn("Rs.60 transferred from A/c ...4321 to:UPI/612300000002. Total Bal:Rs.512.40CR. Avlbl Amt:Rs.512.40(22-04-2025 10:45:31) - Bank of Baroda", "VM-BOBTXN-S", T0 + 5_000)
    d = dedupe([a, b])
    assert len(d.kept) == 1 and d.kept[0].balance == Decimal("512.40") and d.kept[0].vpa == "shop@pty"


def test_self_transfer_linked_by_reference():
    out = txn("Sent Rs.2750.00 From HDFC Bank A/C *1234 To TEST USER On 08/11/25 Ref 612300000003 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808", "VM-HDFCBK-S", T0)
    inc = txn("Your a/c no. XXXXX55 is credited by Rs.2750.00 on 2025-11-08 10:00:01.430, from TEST USER-testuser@okhdfcbank(UPI Ref no 612300000003).Payer Remark - UPI -IOB", "VA-IOBCHN-S", T0 + 4_000)
    d = dedupe([out, inc])
    assert len(d.kept) == 2 and len(d.transfers) == 1
    assert out.type == inc.type == TxnType.TRANSFER


def test_categories():
    c = Categorizer()
    assert c.categorize(txn("Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 612345678901 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808", "VM-HDFCBK-S", T0)) == "Food & Drinks"
    assert c.categorize(txn("Withdrawn Rs.3000 From HDFC Bank Card x9876 At TEST PARK CITY L On 2025-09-10:11:09:22 Bal Rs.21.40 Not You? Call 18002586161/SMS BLOCK DC  9876 to 7308080808", "VM-HDFCBK-S", T0)) == "Other"
    assert c.categorize(txn("Update! INR 50,000.00 deposited in HDFC Bank A/c XX1234 on 30-JAN-26 for A2AINT01-TEST CORP PRIVATE LIMITED-Salary-Salary Jan 26.Avl bal INR 50,016.88. Cheque deposits in A/C are subject to clearing", "VM-HDFCBK-S", T0)) == "Salary"
    # whole-word matching: 'vi' (Vodafone Idea) must not fire inside 'service'; 'tea' not inside 'steam'
    assert c.categorize(txn("Rs.99.00 debited from A/c XX1234 at STEAM SERVICE CENTRE on 12-10-26.", "VM-UCOBNK-S", T0)) != "Food & Drinks"


def test_learned_and_rules_override():
    c = Categorizer(rules=[Rule("merchant", "contains", "DEMO", "Rent", min_amount=1000)])
    t = txn("Sent Rs.3000.00 From HDFC Bank A/C *1234 To S Demo Agencies On 12/10/26 Ref 612345678909 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808", "VM-HDFCBK-S", T0)
    assert c.categorize(t) == "Rent"
    c2 = Categorizer()
    c2.learn("S Demo Agencies", "Medical")
    assert c2.categorize(t) == "Medical"


# --- credit-card bill payment acknowledged twice (synthetic values) ---
DAY = 24 * 3600 * 1000
RECV = "DEAR HDFCBANK CARDMEMBER, PAYMENT OF Rs. {a} RECEIVED TOWARDS YOUR CREDIT CARD ENDING WITH 4455 ON {d}.YOUR AVAILABLE LIMIT IS RS. 20000.00"
CRED = "HDFC Bank Cardmember, Payment of Rs {a} was credited to your card ending 4455 on {d2}."


def _cc(body, ts):
    return txn(body, "VM-HDFCBK-S", ts)


def test_card_payment_pair_merged_across_a_day():
    a = _cc(RECV.format(a="2500.00", d="9-10-2025"), T0)
    b = _cc(CRED.format(a="2500", d2="09/OCT/2025"), T0 + DAY - 3600_000)
    d = dedupe([b, a])
    assert len(d.kept) == 1 and d.duplicates[0][1] == "card_payment_pair"
    assert d.kept[0].sms_body.startswith("DEAR HDFCBANK")          # the earlier SMS is kept


def test_two_real_same_day_card_payments_stay_two():
    msgs = [_cc(RECV.format(a="2500.00", d="9-10-2025"), T0), _cc(RECV.format(a="2500.00", d="9-10-2025") + " ", T0 + 600_000),
            _cc(CRED.format(a="2500", d2="09/OCT/2025"), T0 + DAY), _cc(CRED.format(a="2500", d2="09/OCT/2025") + " ", T0 + DAY + 60_000)]
    d = dedupe(msgs)
    assert len(d.kept) == 2 and sum(r == "card_payment_pair" for _, r in d.duplicates) == 2


def test_card_payment_not_merged_when_amount_or_window_differs():
    a = _cc(RECV.format(a="2500.00", d="9-10-2025"), T0)
    assert len(dedupe([a, _cc(CRED.format(a="2600", d2="09/OCT/2025"), T0 + DAY)]).kept) == 2
    assert len(dedupe([a, _cc(CRED.format(a="2500", d2="09/OCT/2025"), T0 + 4 * DAY)]).kept) == 2


def test_same_amount_with_different_balances_is_two_transactions():
    a = txn("Withdrawn Rs.5000 From HDFC Bank Card x9876 At TEST ATM CITY L On 2025-10-09:11:06:30 Bal Rs.8000.00 Not You? Call 18002586161", "VM-HDFCBK-S", T0)
    b = txn("Withdrawn Rs.5000 From HDFC Bank Card x9876 At TEST ATM CITY L On 2025-10-09:11:07:30 Bal Rs.3000.00 Not You? Call 18002586161", "VM-HDFCBK-S", T0 + 60_000)
    assert len(dedupe([a, b]).kept) == 2
