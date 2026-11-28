"""Regressions for gaps found by the external datasets (tiny-aya, FinnDot, real-format fixtures). Synthetic SMS, English only."""
from decimal import Decimal

import pytest

from koin import Sms, TxnType, parse

EX, IN, CR, INV = TxnType.EXPENSE, TxnType.INCOME, TxnType.CREDIT, TxnType.INVESTMENT

CASES = [
    # glued tokens
    ("VM-ICICIB-S", "NEFT credit of Rs 1,61,300received in A/c **6768 from ROHIT DAS. Ref P435295511137813.", (IN, "161300")),
    ("VM-KOTAKB-S", "₹9,725.00debited from a/c x1332 on 05/04/2025 to VPA meera@okaxis. Avl bal INR85.28.", (EX, "9725.00")),
    ("VM-PNBSMS-S", "RS.75000.00CREDITED TO A/C XXXX6120 BY IMPS FROM ANJALI MISHRA ON 18-07-2026.REF 619900123456.", (IN, "75000.00")),
    # trailing promo sentence must not void a real alert, nor supply the amount
    ("VM-AXISBK-S", "Txn of Rs.2.00 on Card **** 4613 at BOOKMYSHOW. Ref 054828266178. Earn 2X reward points on weekend spends.", (EX, "2.00")),
    ("VM-SBIINB-S", "Rs.247.06 refund from AMAZON credited to A/c XX1479. Avl bal Rs.22,691.00. Get 5% cashback up to Rs.100 on your next txn!", (IN, "247.06")),
    ("VM-HDFCBK-S", "ATM withdrawal of Rs.405 from A/c XXXX1096 on 02-05-26. Download our app for details.", (EX, "405")),
    # a standalone promo is still a promo
    ("VM-AXISBK-S", "Get 5% cashback up to Rs.100 on your next txn! Click here.", None),
    # phrasings without "debited"
    ("VM-KOTAKB-S", "Payment Successful! INR 149.00 from A/c ****1001 to SWIGGY via KOTAK NetBanking.", (EX, "149.00")),
    ("VM-UNIONB-S", "UNION: Rupees 199.99 debited for UPI/SWIGGY/UPI on 15-06-26 A/c 1001", (EX, "199.99")),
    ("VM-SBIINB-S", "AutoPay of Rs.32,592.80/- for JIO FIBER executed from A/c x0088 on 2025-10-09.", (EX, "32592.80")),
    ("VM-BOBTXN-S", "Cash withdrawal of INR 540.63 from your A/c ending 7880. Bal: Rs.21.18.", (EX, "540.63")),
    ("VM-HDFCBK-S", "Your RTGS of Rs.268.46/- to ARJUN NAIR from A/c **4760 is successful. Ref No 221510475510.", (EX, "268.46")),
    ("CP-SBICRD-S", "Transaction of Rs.799.00 made on your SBI Credit Card ending 3456 at NETFLIX COM on 20/10/26.", (CR, "799.00")),
    ("CBSSBI", "Dear Customer, Your A/C XXXXX347302 has a credit by Transfer of Rs 310.00 on 13/10/26 by Bank. Avl Bal Rs 18,560.50.-SBI", (IN, "310.00")),
    ("HDFCBK", "SIP Txn Successful! Your Monthly SIP for Rs.1000.0 placed on 23/05/2026 in MF EXAMPLE FUND. For details login to HDFC Bank SmartWealth.", (INV, "1000.0")),
    # direction
    ("VM-FEDBNK-S", "Nippon India Mutual Fund has received Rs 1000.00 from your A/c 3363 via NEFT on 02-Jan-2026. Ref no. FBBT260023158681", "not_income"),
    ("VM-SBIUPI-S", "Rs 1,250 debited from your a/c XX3390 on 05-09-26 for UPI txn to IRCTC has been reversed. UPI Ref 512309871234.", (IN, "1250")),
    # foreign currency without a space / as a symbol
    ("ADCBAlert", "Your debit card XXX1234 linked to acc. XXX810001 was used for USD50.25 on Jul 11 2024 at ONLINEPLATFORM,GE.", (EX, "50.25")),
    ("SCHWAB", "Schwab: $49.99 ACH debit to SWIGGY from account ending 1234. Available $15000.00", (EX, "49.99")),
    # must stay rejected
    ("VM-HDFCBK-S", "Your UPI-Mandate for Rs 119.00 is successfully created towards NETFLIX. Money will be debited on the due date.", None),
    ("VM-SBIINB-S", "INR441,243.70will be debited from A/c *2509 on 01.02.2025 towards TATA PLAY AutoPay. Please maintain sufficient balance.", None),
    ("VM-ICICIB-S", "31 Mar 2026 ko SIP MUTUAL FUND AutoPay ke liye A/c x8579 se INR 1,960 debit honge. Kripya sufficient balance rakhein.", None),
    ("VM-IOBCHN-S", "Dear Customer, Cash withdrawal using UPI from non IOB ATM will be chargeable at Rs20 + GST after 3/5 txns per month.", None),
]


@pytest.mark.parametrize("sender,body,expected", CASES, ids=[c[1][:45] for c in CASES])
def test_english_fix(sender, body, expected):
    t = parse(Sms(body, sender, 0)).transaction
    if expected is None:
        assert t is None, f"false positive {t.type} {t.amount}"
    elif expected == "not_income":
        assert t is None or t.type != IN
    else:
        assert t is not None
        assert (t.type, t.amount) == (expected[0], Decimal(expected[1]))


def test_indic_digits_are_normalised():
    from koin.text import normalize
    assert normalize("₹२५,०००.००") == "₹25,000.00"


def test_merchants_on_new_layouts():
    m = lambda s, b: parse(Sms(b, s, 0)).transaction.merchant
    assert m("VM-UNIONB-S", "UNION: Rupees 199.99 debited for UPI/SWIGGY/UPI on 15-06-26 A/c 1001") == "SWIGGY"
    assert m("VM-SBIINB-S", "AutoPay of Rs.32,592.80/- for JIO FIBER executed from A/c x0088 on 2025-10-09.") == "JIO FIBER"
    assert m("VM-HDFCBK-S", "YOUR A/C XXXXXX8959 HAS BEEN CREDITED WITH RS.2,152/- BY IMPS FROM BLUEWAVE SERVICES PVT LTD. UTR 106227077659.").startswith("BLUEWAVE")
