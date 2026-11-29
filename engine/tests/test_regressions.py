"""Synthetic SMS (masked, no personal data):
 * PennyWise / kharcha-core bugs found during the research -> must NOT reproduce here;
 * formats from banks with no dedicated template -> generic extractor must read them.
"""
from decimal import Decimal

import pytest

from koin.engine import parse
from koin.models import Sms, TxnType


def P(body, sender):
    return parse(Sms(body, sender, 0))


# ---- PennyWise bugs that must not reproduce ----------------------------------------------

@pytest.mark.parametrize("body,sender", [
    ("Rs.500.00 debited from A/c XX1234 on 12-10-26 for UPI txn to SWIGGY. Transaction failed. Amount will be reversed. -SBI", "AD-SBIBNK-S"),
    ("UPI transaction of Rs 500.00 to merchant@ybl failed. Money debited, if any, will be refunded in 3 working days. -Axis Bank", "AX-AXISBK-S"),
    ("Alert! Your HDFC Bank UPI transfer of 87.00 on 13-08-25 has timed out. We'll update you on the status in transaction + 1 day. UPI Ref No. 612300000004", "VM-HDFCBK-S"),
])
def test_failed_or_pending_is_not_booked(body, sender):
    r = P(body, sender)
    assert r.transaction is None and r.rejected.reason in ("failed", "pending")


def test_reversal_credit_is_income_not_dropped():
    t = P("Rs.250.00 credited to HDFC Bank A/c XX1234 on 12-10-26 as reversal of failed UPI txn Ref 612345678901.", "VM-HDFCBK-S").transaction
    assert t and t.type == TxnType.INCOME and t.amount == Decimal("250.00")
    t2 = P("HDFC Bank : Your UPI transaction of 2500.00 has been reversed in your account due to technical problem (UPI Ref no. 612300000005)", "VM-HDFCBK-S").transaction
    assert t2 and t2.type == TxnType.INCOME and t2.amount == Decimal("2500.00")


def test_outgoing_neft_confirmation_is_not_income():
    r = P("HDFC Bank : NEFT money transfer Txn No HDFCN10000000000000001 for Rs INR 15,000.00 has been credited to TEST USER on 09-10-2025 at 10:15:30", "VM-HDFCBK-S")
    assert r.transaction is None and r.rejected.reason == "transfer_confirmation"


def test_balance_is_not_read_as_amount():
    t = P("Dear BOB UPI User: Your account is credited with 100.00 on 2025-06-07 11:09:36 AM by UPI Ref No 612300000006 AvlBal:Rs 812.30 - BOB", "VM-BOBSMS-S").transaction
    assert t.amount == Decimal("100.00") and t.balance == Decimal("812.30")


def test_observes_is_not_bse_investment():
    t = P("Rs.2750.00 Debited to SB-xxx1234 AcBal:8.25 CLRBal: 8.25 [UPI/612399 ] TEST BRANCH on 01-12-2025 21:18:21.IOB observes VAW 2025.", "VM-IOBCHN-S").transaction
    assert t.type == TxnType.EXPENSE and t.account_last4 == "1234" and t.reference == "612399" and t.merchant is None


def test_generic_does_not_type_observes_as_investment():
    t = P("Your A/c XX9876 debited by Rs.75.00 on 01-12-2025 to TEST SHOP. Bank observes fraud awareness week.", "VM-UCOBNK-S").transaction
    assert t.type == TxnType.EXPENSE


def test_promo_with_amount_is_rejected():
    assert P("Get cashback of Rs.100 on your next UPI payment of Rs.500 or more using HDFC Bank card. T&C apply", "VM-HDFCBK-S").transaction is None
    assert P("SAVE up to Rs.12,000 a year on Shopping, Gifting, Travel & more with your Debit Card on PayZapp SHOP", "VM-HDFCBK-S").transaction is None


def test_otp_and_future_debit_rejected():
    assert P("123456 is OTP for txn of INR 1,500.00 at AMAZON on HDFC Bank card ending 1234. Valid for 10 mins. Do not share.", "VM-HDFCBK-S").rejected.reason == "otp"
    assert P("Rs.649.00 will be debited from A/c XX1234 on 15-10-26 for Netflix UPI AutoPay mandate.", "VM-HDFCBK-S").rejected.reason == "future_debit"
    assert P("TEST CO has requested money from you on Google Pay. On approving the request, INR 300.00 will be debited from your A/c - Axis Bank", "AX-AXISBK-S").rejected.reason == "collect_request"


def test_helpline_number_is_never_the_merchant():
    t = P("ICICI Bank Acct XX123 debited for Rs 150.00 on 12-Oct-26; SWIGGY credited. UPI:612345678902. Call 18002662 for dispute. SMS BLOCK 123 to 9215676766.", "JD-ICICIT-S").transaction
    assert t.amount == Decimal("150.00") and t.type == TxnType.EXPENSE
    assert t.merchant is None or not t.merchant.isdigit()
    assert t.reference == "612345678902"


def test_card_limit_kept_separate_from_balance():
    t = P("Spent INR 623 using Axis Bank Credit Card no. XX1234 on 24-10-26 17:31:29 IST at SWIGGY FOOD. Avl limit: INR 50376.49. Not you? SMS BLOCK 1234 to +919951860002.", "AX-AXISBK-S").transaction
    assert t.type == TxnType.CREDIT and t.amount == Decimal("623") and t.credit_limit == Decimal("50376.49") and t.balance is None
    assert t.merchant == "SWIGGY FOOD"


def test_sbi_refno_is_extracted():
    t = P("Dear UPI user A/C X1234 debited by 75.0 on date 12Oct26 trf to ZEPTO MARKETPLA Refno 612345678903 If not u? call-1800111109 for other services-18001234-SBI", "BZ-SBIUPI-S").transaction
    assert t.reference == "612345678903" and t.merchant == "ZEPTO MARKETPLA" and t.amount == Decimal("75.0")


def test_unicode_styled_sbi_card_text():
    t = P("Rs.90.00 𝗌𝗉𝖾𝗇𝗍 𝗈𝗇 𝗒𝗈𝗎𝗋 𝖲𝖡𝖨 𝖢𝗋𝖾𝖽𝗂𝗍 𝖢𝖺𝗋𝖽 𝖾𝗇𝖽𝗂𝗇𝗀 5667 at SUPREMEGOURMET on 13/02/26.", "AD-SBICRD-S").transaction
    assert t and t.type == TxnType.CREDIT and t.amount == Decimal("90.00") and t.account_last4 == "5667"


# ---- banks without templates: generic extractor -------------------------------------------

CASES = [
    # body, sender, amount, type, account, merchant/vpa substring, reference, balance
    ("Sent Rs.15.00 from Kotak Bank AC X1234 to paytmqr2880XXXX@paytm on 14-10-25.UPI Ref 123456789012. Not you, https://kotak.com/KBANKT/Fraud",
     "VM-KOTAKB-S", "15.00", "EXPENSE", "1234", "paytmqr", "123456789012", None),
    ("Received Rs.250.00 in your Kotak Bank AC X3333 from john.doe@oksbi on 14-10-25.UPI Ref 222222222222. Not you, https://kotak.com/KBANKT/Fraud",
     "VM-KOTAKB-S", "250.00", "INCOME", "3333", "john.doe@oksbi", "222222222222", None),
    ("Ac XX1234 Debited with Rs.5000.00, 20-02-2026 07:47:16. Aval Bal Rs.27000.00 CR. Helpline 18001800/18002021-PNB",
     "VM-PUNBNK-S", "5000.00", "EXPENSE", "1234", None, None, "27000.00"),
    ("An amount of INR 200.00 has been DEBITED to your account XXX123 on 12/10/2026 towards UPI/612345678905/PAYTM. Total Avail.bal INR 5,000.00. - Canara Bank",
     "AD-CANBNK-S", "200.00", "EXPENSE", "123", "PAYTM", "612345678905", "5000.00"),
    ("A/c *XX1234 debited by Rs 1234.00 towards xxxx.yyyy@icici. RRN: 510048508040. Not You? call 18602677777- IndusInd Bank.",
     "VM-INDUSB-S", "1234.00", "EXPENSE", "1234", "xxxx.yyyy@icici", "510048508040", None),
    ("A/C *XX1234 credited by Rs 25000.00 from xxxx.yyyy@ybl. RRN:510048508040. Avl Bal:105502.12. Not you? Call 18602677777 - IndusInd bank.",
     "VM-INDUSB-S", "25000.00", "INCOME", "1234", "xxxx.yyyy@ybl", "510048508040", "105502.12"),
    ("Debited Rs 123.45 from a/c X9999 on 10Jan26 12:34 via UPI to sampleshop@o. Ref 123456789012.Bal Rs 1245.46. Not you?Call 0000000000 -Federal Bank",
     "AD-FEDBNK-S", "123.45", "EXPENSE", "9999", "sampleshop", "123456789012", "1245.46"),
    ("Your A/C XXXXXXX1234 is debited by INR 68.00 on 06/08/25 17:36. New Bal :INR 5000.00",
     "AD-IDFCFB-S", "68.00", "EXPENSE", "1234", None, None, "5000.00"),
    ("INR 404.36 spent on YES BANK Card X3349 @UPI_C N S FUEL PORT 24-08-2025 06:17:25 pm. Avl Lmt INR 211,476.24. SMS BLKCC 3349 to 9840909000 if not you",
     "AD-YESBNK-S", "404.36", "CREDIT", "3349", None, None, None),
    ("Rs.2.00 credited to a/c *8175 on 07/10/2025 by a/c linked to VPA someone@axisbank (UPI Ref no 981408452805).Indian Bank",
     "AD-INDBNK-S", "2.00", "INCOME", "8175", "someone@axisbank", "981408452805", None),
    ("INR 2000.00 debited from A/c no. XX589034 on AXIS BANK L 04-11-2025 16:06:39 IST. Avl bal: INR 98919.81. Not you? SMS BLOCKCARD XX0192 to +919951860002 - Axis Bank",
     "AX-AXISBK-S", "2000.00", "EXPENSE", "9034", None, None, "98919.81"),
    ("USD 11.80 spent using ICICI Bank Card XX7004 on 03-Sep-25 on JetBrains AI. Avl Limit: INR 17,95,899.53. If not you, call 1800 2662/SMS BLOCK 7004 to 9215676766.",
     "JD-ICICIT-S", None, None, None, None, None, None),   # foreign currency: must not book INR 17,95,899.53 as the amount
]


@pytest.mark.parametrize("body,sender,amount,ttype,acct,cp,ref,bal", CASES)
def test_generic_banks(body, sender, amount, ttype, acct, cp, ref, bal):
    t = P(body, sender).transaction
    if amount is None:
        assert t is None or t.amount != Decimal("1795899.53")
        return
    assert t is not None, body
    assert t.amount == Decimal(amount)
    assert t.type.value == ttype
    assert t.account_last4 == acct
    if cp:
        assert cp.lower() in ((t.merchant or "") + " " + (t.vpa or "")).lower()
    if ref:
        assert t.reference == ref
    if bal:
        assert t.balance == Decimal(bal)


def test_iob_sb_debited_from_with_bracket_name():
    # IOB also writes "Debited from SB-"; the bracketed narration is the payee (synthetic data)
    t = P("Rs.6000.00 Debited from SB-xxx1234 AcBal:2224.40 CLRBal: 2224.40 [S TESTNAME ] SAMPLE NAGAR on 23-11-2026 13:18:24.IOB.", "VM-IOBCHN-T").transaction
    assert t.template == "IOB_SB_DRCR"
    assert t.type.value == "EXPENSE" and t.account_last4 == "1234"
    assert t.payee == "S Testname" and t.payee_type == "person"
    assert str(t.balance) == "2224.40"
