"""Every bug the PennyWise bug hunt confirmed, replayed against koin (synthetic SMS, no personal data).
Numbers refer to rows in ../../BUGS_REPORT.md (PennyWise bug-hunt table)."""
from decimal import Decimal

import pytest

from koin.engine import parse
from koin.models import Sms, TxnType

IN, OUT, CARD = TxnType.INCOME, TxnType.EXPENSE, TxnType.CREDIT


def P(body, sender):
    return parse(Sms(body, sender, 0))


# (bug#, sender, body, expected) ; expected = None -> must be rejected, else (type, amount)
CASES = [
    (1, "VM-ICICIB-S", "ICICI Bank Acct XX123 debited for Rs 820.00 on 05-Nov-26; SAI DISCOUNT STORE credited. UPI:612345678942. Call 18002662 for dispute.", (OUT, "820.00")),
    (1, "VM-ICICIB-P", "Get a personal loan of Rs 5,00,000 credited to your account in minutes. Exclusive offer for you. Apply now.", None),
    (2, "AX-KOTAKB-S", "INR 500.00 debited from your Kotak A/c XX1234 on 05-11-26 towards TEST SHOP. Avl Bal Rs.12,345.00", (OUT, "500.00")),
    (2, "AX-IDFCFB-S", "INR 500.00 debited from your IDFC FIRST Bank A/c XX1234 on 05-11-26 towards TEST SHOP. Avl Bal Rs.12,345.00", (OUT, "500.00")),
    (3, "AX-AXISBK-S", "INR 1200.00 credited to your Axis Bank Credit Card XX5678 on 05-11-26 towards refund from AMAZON. Avl Limit: INR 50000.00", (IN, "1200.00")),
    (3, "VM-KOTAKB-S", "Rs.1200.00 refunded to your Kotak Credit Card XX5678 on 05-11-26 by AMAZON. Avl limit Rs.50000.00", (IN, "1200.00")),
    (3, "AD-SBICRD-S", "Refund of Rs.1,200.00 from AMAZON has been credited to your SBI Credit Card ending 5678 on 05/11/26.", (IN, "1200.00")),
    (4, "AD-SBIBK-S", "Your A/c XX1234 debited by Rs.10000.00 on 05Nov26 towards SBI Credit Card payment. -SBI", (OUT, "10000.00")),
    (5, "AX-AXISBK-S", "INR 25000.00 credited to A/c no. XX9876 of TEST NAME from your A/c no. XX1234 on 05-11-26 via NEFT. Ref AXN123456789", "not_income"),
    (5, "AD-CANBNK-S", "Your NEFT of INR 25,000.00 to TEST NAME is credited to beneficiary a/c XX9876 on 05-11-26. -Canara Bank", "not_income"),
    (5, "VM-HDFCBK-S", "Rs.25,000.00 has been received from your HDFC Bank A/c XX1234 by TEST NAME on 05-11-26.", "not_income"),
    (6, "VM-HDFCLI-S", "We have received Rs.25,000.00 towards renewal premium for Policy No. 12345678. Thank you - HDFC Life", None),
    (6, "VM-SBILIF-S", "Premium of Rs.12,000.00 for Policy 87654321 has been debited from your bank account. - SBI Life", None),
    (6, "VM-ICICIL-S", "Dear Customer, payment of Rs 8,000.00 received for policy 1122334455. - ICICI Lombard", None),
    (7, "AD-SBIBK-S", "Your A/c XX1234 credited by Rs.50.00 on 05-11-26 as cashback for Airtel Postpaid bill payment. -SBI", (IN, "50.00")),
    (7, "VM-HDFCBK-S", "Your HDFC Bank Credit Card XX5678 has an unpaid amount of Rs.12,345.00. Kindly pay to avoid charges.", None),
    (7, "AD-SBIBK-S", "NACH debit of Rs.5,000.00 for loan EMI returned unpaid due to insufficient funds. -SBI", None),
    (8, "AD-SBIBK-S", "Rs.500.00 debited earlier from your A/c XX1234 on 01-11-26 has been credited back on 05-11-26. -SBI", (IN, "500.00")),
    (8, "AD-CANBNK-S", "Rs.500.00 credited to A/C XX1234 on 05-11-26 against reversal of Dr. INR 500.00 -Canara Bank", (IN, "500.00")),
    (9, "AX-KOTAKB-S", "UPI txn of Rs.500.00 to TEST SHOP from Kotak A/c XX1234 declined on 05-11-26. Amount not debited.", None),
    (9, "VM-HDFCBK-S", "Txn of Rs.500.00 on HDFC Bank Card XX5678 at AMAZON declined due to insufficient balance. Amount has not been debited.", None),
    (9, "VM-ICICIB-S", "Your UPI txn of Rs 500.00 to TEST SHOP has failed. -ICICI Bank", None),
    (10, "VM-IOBCHN-S", "Your a/c no XXXXX1234 will be debited for Rs.999.00 on 10-12-2026 towards NETFLIX mandate -IOB", None),
    (10, "AX-KOTAKB-S", "Rs.999.00 shall be debited from your Kotak A/c XX1234 on 10-12-26 towards NETFLIX.", None),
    (10, "AX-AXISBK-S", "Rs.999.00 is scheduled to be debited from A/c XX1234 on 10-12-26 for NETFLIX.", None),
    (10, "VM-HDFCBK-S", "Refund of Rs.500.00 will be credited to your A/c XX1234 in 5-7 working days.", None),
    (11, "VM-ICICIB-S", "Congratulations! 500 reward points credited to your ICICI Bank Credit Card XX5678 for spends of Rs 50,000.", None),
    (12, "AD-CANBNK-S", "Rs..500.00 paid thru A/C XX1234 on 05-11-26 to TEST SHOP UPI Ref 612345678912 -Canara Bank", (OUT, "500.00")),
    (12, "AX-KOTAKB-S", "INR.500.00 debited from Kotak A/c XX1234 on 05-11-26 to TEST SHOP.", (OUT, "500.00")),
    (13, "VM-HDFCBK-S", "Sent Rs.240.00 From HDFC Bank A/C *1234 To DOTPE PRIVATE LIMITED On 05/11/26 Ref 612345678913 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808", (OUT, "240.00")),
    (13, "AD-SBIBK-S", "Your A/c XX1234 credited by Rs.1,000.00 on 05-11-26 from EDWIN JOSEPH. -SBI", (IN, "1000.00")),
    (13, "VM-IOBCHN-S", "Your a/c no XXXXX1234 debited by Rs.300.00 on 05-11-2026 as per your request -IOB", (OUT, "300.00")),
    (14, "VM-HDFCBK-S", "Sent Rs.1500.00 From HDFC Bank A/C *1234 To BSES RAJDHANI POWER LTD On 05/11/26 Ref 612345678914 Not You? Call 18002586161/SMS BLOCK UPI to 7308080808", (OUT, "1500.00")),
    (14, "AD-SBIBK-S", "Rs.295.00 debited from A/c XX1234 on 05-11-26 towards ECS return charges. -SBI", (OUT, "295.00")),
    (15, "VM-HDFCBK-S", "Rs.50.00 debited from HDFC Bank A/c XX1234 on 05-11-26 towards Cashback Reversal.", (OUT, "50.00")),
    (16, "AD-SBIBK-S", "Rs.5,000.00 has been transferred to your A/c XX1234 from TEST NAME. -SBI", (IN, "5000.00")),
    (17, "VM-ICICIB-S", "ICICI Bank Acct XX123 debited with Rs 5,000.00 on 05-Nov-26 & Acct XX456 credited.IMPS:612345678929", (OUT, "5000.00")),
    (21, "AD-CANBNK-S", "A/C XX1234 Cr. INR 3000.00 on 05-11-26 by UPI/612345678912 -Canara Bank", (IN, "3000.00")),
    (21, "AX-AXISBK-S", "A/c no. XX1234 Cr INR 3000.00 on 05-11-26 by UPI/612345678913", (IN, "3000.00")),
    # 22: the fee is what this SMS debits (the IMPS itself has its own SMS), so 5.90 is correct here.
    (22, "VM-HDFCBK-S", "Charges of Rs.5.90 incl GST debited for IMPS of Rs.25,000.00 from A/c XX1234 on 05-11-26", (OUT, "5.90")),
    (23, "VM-FEDBNK-S", "Your available balance for a/c no(s) SBA1234 is INR 1,234.56.", None),
    (25, "AD-SBIBK-S", "Your A/c XX1234 credited with Rs.1.5 lakh on 05-11-26 from TEST NAME. -SBI", (IN, "150000")),
]


@pytest.mark.parametrize("bug,sender,body,expected", CASES, ids=[f"bug{c[0]}-{i}" for i, c in enumerate(CASES)])
def test_pennywise_bug_does_not_reproduce(bug, sender, body, expected):
    r = P(body, sender)
    t = r.transaction
    if expected is None:
        assert t is None, f"should be rejected, got {t and (t.type, t.amount)}"
    elif expected == "not_income":
        assert t is None or t.type != IN
    else:
        assert t is not None, f"missed (rejected as {r.rejected and r.rejected.reason})"
        assert (t.type, t.amount) == (expected[0], Decimal(expected[1]))


def test_bug4_bill_payment_does_not_create_phantom_card():
    t = P("Your A/c XX1234 debited by Rs.10000.00 on 05Nov26 towards SBI Credit Card payment. -SBI", "AD-SBIBK-S").transaction
    assert t.is_from_card is False


def test_bug26_no_junk_merchants():
    t = P("INR 500.00 debited from your Kotak A/c XX1234 on 05-11-26 towards TEST SHOP. Avl Bal Rs.12,345.00", "AX-KOTAKB-S").transaction
    assert t.merchant == "TEST SHOP"
