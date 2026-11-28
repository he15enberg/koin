"""Template-based ground-truth structurer for Bankbox SMS exports."""
import re, sys, json, csv, collections, datetime
from decimal import Decimal
sys.path.insert(0, sys.argv[1]); from load import load

A = r'(?P<amt>[\d,]*\.?\d+)'
def amt(x):
    if not x: return None
    x = x.replace(',', '').strip('.')
    try: return Decimal(x)
    except Exception: return None
M = lambda p: re.compile(p, re.I)

# (id, bank, regex, type, channel, extra) -- regex is full-match on whitespace-normalised body
T = [
 ("HDFC_UPI_SENT", "HDFC Bank", M(r'Sent Rs\.? ?'+A+r' From HDFC Bank A/C [*X]*(?P<acct>\d+) To (?P<cp>.+?) On (?P<date>\d{2}/\d{2}/\d{2}) Ref (?P<ref>\d+) Not You\?.*'), "EXPENSE", "UPI"),
 ("HDFC_UPI_CREDIT", "HDFC Bank", M(r'Credit Alert! Rs\.? ?'+A+r' credited to HDFC Bank A/c X*(?P<acct>\d+) on (?P<date>\d{2}-\d{2}-\d{2}) from VPA (?P<vpa>\S+) \(UPI (?P<ref>\d+)\)'), "INCOME", "UPI"),
 ("IOB_SB_DRCR", "Indian Overseas Bank", M(r'Rs\. ?'+A+r' (?P<dir>Debited|Credited) to SB-x*(?P<acct>\d+) AcBal: ?(?P<bal>-?[\d,.]+) CLRBal: ?(?P<clr>-?[\d,.]+) (?P<narr>.*?) ?on (?P<date>\d{2}-\d{2}-\d{4}) (?P<time>\d{2}:\d{2}:\d{2})\.IOB\b.*'), None, None),
 ("IOB_PAYEE_DEBIT", "Indian Overseas Bank", M(r'Your a/c X*(?P<acct>\d+) debited for payee (?P<cp>.+?) for Rs\. ?'+A+r' on (?P<date>\d{4}-\d{2}-\d{2}), ref (?P<ref>\d+)\. ?If not you.*'), "EXPENSE", None),
 ("BOB_TRANSFERRED", "Bank of Baroda", M(r'Rs\.? ?'+A+r' transferred from A/c \.*X*(?P<acct>\d+) to:(?P<narr>.+?)\. Total Bal:Rs\.? ?(?P<bal>[\d,.]+)(?:CR|DR)\. Avlbl Amt:Rs\.? ?(?P<avl>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\) - Bank of Baroda'), "EXPENSE", None),
 ("BOB_CREDITED_THRU", "Bank of Baroda", M(r'Rs\.? ?'+A+r' Credited to A/c \.*X*(?P<acct>\d+) thru (?P<narr>\S+?) by (?P<cp>.+?)\. Total Bal:Rs\.? ?(?P<bal>[\d,.]+)(?:CR|DR)\. Avlbl Amt:Rs\.? ?(?P<avl>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\) - Bank of Baroda'), "INCOME", None),
 ("BOB_DEBITED_CREDITED_TO", "Bank of Baroda", M(r'Rs\.? ?'+A+r' debited from A/C X*(?P<acct>\d+) and credited to (?P<vpa>\S+?) UPI Ref:? ?(?P<ref>\d+)\.? Not you\?.*'), "EXPENSE", "UPI"),
 ("BOB_DR_CR", "Bank of Baroda", M(r'Rs\.? ?'+A+r' Dr\. from A/C X*(?P<acct>\d+) and Cr\. to (?P<vpa>\S+?)\.? Ref:? ?(?P<ref>\d+)\. AvlBal: ?Rs\.? ?(?P<bal>[\d,.]+)\((?P<date>[\d:]+) (?P<time>[\d:]+)\)\. Not you\?.*'), "EXPENSE", "UPI"),
 ("BOB_DEBITED_TRF", "Bank of Baroda", M(r'Rs\.? ?'+A+r' debited from A/C X*(?P<acct>\d+) and trf to (?P<vpa>\S+?)\.? Ref:? ?(?P<ref>\d+)\. Avl Bal: ?(?:Rs\.? ?)?(?P<bal>[\d,.]+)\.? Not you\?.*'), "EXPENSE", "UPI"),
 ("BOB_UPI_CREDITED", "Bank of Baroda", M(r'Dear BOB UPI User[,:] your account is credited (?:with )?(?:(?:INR|Rs\.?) ?)?'+A+r' on (?:Date )?(?P<date>\d{4}-\d{2}-\d{2}|\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+(?: [AP]M)?) by UPI Ref No (?P<ref>\d+)(?:;? ?AvlBal: ?(?:Rs\.? ?)?(?P<bal>[\d,.]+))? - BOB'), "INCOME", "UPI"),
 ("SBI_UPI_DEBIT", "State Bank of India", M(r'Dear UPI user A/C X*(?P<acct>\d+) debited by '+A+r' on date (?P<date>\d{2}[A-Za-z]{3}\d{2}) trf to (?P<cp>.+?) Refno (?P<ref>\d+)\.? ?If not u\?.*'), "EXPENSE", "UPI"),
 ("SBI_UPI_CREDIT", "State Bank of India", M(r'Dear SBI User, your A/c X*(?P<acct>\d+)-credited by Rs\.? ?'+A+r' on (?P<date>\d{2}[A-Za-z]{3}\d{2}) transfer from (?P<cp>.+?) Ref No (?P<ref>\d+) -SBI'), "INCOME", "UPI"), ("HDFC_CARD_SPENT", "HDFC Bank", M(r'Spent Rs\.? ?'+A+r' On HDFC Bank Card (?P<acct>\d+) At \.*(?P<cp>.+?)_? On (?P<date>\d{4}-\d{2}-\d{2}):(?P<time>[\d:]+)\.? ?Not You\?.*BLOCK (?P<card>P?CC|DC).*'), "CREDIT", "CARD"),
 ("HDFC_ATM_WITHDRAWN", "HDFC Bank", M(r'Withdrawn Rs\.? ?'+A+r' From HDFC Bank Card x?(?P<acct>\d+) At (?P<cp>.+?) On (?P<date>\d{4}-\d{2}-\d{2}):(?P<time>[\d:]+) Bal Rs\.? ?(?P<bal>[\d,.]+) Not You\?.*'), "EXPENSE", "ATM"),
 ("HDFC_IMPS_SENT", "HDFC Bank", M(r'IMPS INR '+A+r' sent from HDFC Bank A/c X*(?P<acct>\d+) on (?P<date>\d{2}-\d{2}-\d{2}) To A/c x*(?P<to>\d+) Ref-? ?(?P<ref>\d+) Not you\?.*'), "EXPENSE", "IMPS"),
 ("HDFC_DEPOSIT", "HDFC Bank", M(r'Update! INR '+A+r' deposited in HDFC Bank A/c X*(?P<acct>\d+) on (?P<date>\d{2}-[A-Z]{3}-\d{2}) for (?P<narr>.+?)\.? ?Avl bal:? INR (?P<bal>[\d,.]+)\..*'), "INCOME", None),
 ("HDFC_UPI_REVERSED", "HDFC Bank", M(r'HDFC Bank ?: Your UPI transaction of '+A+r' has been reversed in your account due to technical problem \(UPI Ref no\.? (?P<ref>\d+)\)'), "INCOME", "UPI"),
 ("IOB_UPI_CREDITED", "Indian Overseas Bank", M(r'Your a/c no\. X*(?P<acct>\d+) is credited by Rs\. ?'+A+r' on (?P<date>\d{4}-\d{2}-\d{2}) (?P<time>\d{2}(?::\d{2}:\d{2})?)[.\d]*, from (?P<cp>.+?)\(UPI Ref no (?P<ref>\d+)\)\..*-IOB'), "INCOME", "UPI"),
 ("IOB_NETBANKING", "Indian Overseas Bank", M(r'You have done a (?P<narr>Transaction|Tax/Bill payment) (?:from|through) (?:your )?IOB internet banking on (?P<date>\d{2}/\d{2}/\d{4}) for Rs\. ?'+A+r' from A/c no ?: ?\d*x*(?P<acct>\d+)\..*'), "EXPENSE", "NETBANKING"),
 ("SBI_UPI_CREDIT2", "State Bank of India", M(r'Dear SBI UPI User, ur A/c ?X*(?P<acct>\d+) credited by Rs\.? ?'+A+r' on (?P<date>\d{2}[A-Za-z]{3}\d{2}) by (?P<cp>.*?) ?\(Ref no (?P<ref>\d+)\)'), "INCOME", "UPI"), ("HDFC_NEFT_DEDUCTED", "HDFC Bank", M(r'Amt Deducted! Rs\.? ?'+A+r' from your HDFC Bank A/c X*(?P<acct>\d+) for NEFT transaction via HDFC Bank Online Banking.*'), "EXPENSE", "NEFT"),
 ("HDFC_PAID_CC_BILL", "HDFC Bank", M(r'Alert! Paid Rs\.? ?'+A+r' For: (?P<cp>Credit Card payment) From HDFC Bank A/c X*(?P<acct>\d+) Via Online Banking\.?'), "EXPENSE", "NETBANKING"),
 ("HDFC_CC_PAYMENT_CREDITED", "HDFC Bank", M(r'HDFC Bank Cardmember, Payment of Rs\.? ?'+A+r' was credited to your card ending (?P<acct>\d+) on (?P<date>\d{2}/[A-Z]{3}/\d{4})\.?'), "INCOME", "CARD"),
 ("HDFC_CC_PAYMENT_RECEIVED", "HDFC Bank", M(r'DEAR HDFCBANK CARDMEMBER, PAYMENT OF Rs\.? ?'+A+r' RECEIVED TOWARDS YOUR CREDIT CARD ENDING WITH (?P<acct>\d+) ON (?P<date>\d{1,2}-\d{1,2}-\d{4})\.? ?YOUR AVAILABLE LIMIT IS RS\.? ?(?P<lim>[\d,.]+)'), "INCOME", "CARD"),
 ("IOB_DEBITED_TOWARDS", "Indian Overseas Bank", M(r'Your account has been debited towards X*(?P<acct>\d+) for Rs\. ?'+A+r' on (?P<date>\d{2}/\d{2}/\d{4})\..*-IOB'), "EXPENSE", None),
 ("IOB_IMPS_CREDITED", "Indian Overseas Bank", M(r'Dear Customer, Your A/C:X*(?P<acct>\d+) is credited by Rs\. ?'+A+r' on (?P<date>\d{2}/\d{2}/\d{4}) from a/c X*(?P<cp>\d+) \(IMPS Ref id:(?P<ref>\d+)\).*'), "INCOME", "IMPS"),
 ("IOB_UPI_LITE_TOPUP", "Indian Overseas Bank", M(r'Dear Customer, UPI LITE has been enabled on \w+ for a/c no\.X*(?P<acct>\d+) with successful top-up of Rs\. ?'+A+r' on (?P<date>\d{4}-\d{2}-\d{2}), Ref No (?P<ref>\d+)-IOB\.'), "TRANSFER", "UPI_LITE"),
 ("BOB_CREDITED_FROM", "Bank of Baroda", M(r'Rs\.? ?'+A+r' Credited to A/c \.*(?P<acct>\d+) from:(?P<cp>\S+?)\. Total Bal:Rs\.? ?(?P<bal>[\d,.]+)CR\. Avlbl Amt:Rs\.? ?(?P<avl>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\) - Bank of Baroda'), "INCOME", None),
 ("BOB_ATM_WITHDRAWN", "Bank of Baroda", M(r'Rs\.? ?'+A+r' withdrawn from A/c \.*(?P<acct>\d+) at (?P<cp>ATM TID \S+) Ref\.(?P<ref>\d+) Avlbl Amt:Rs\.? ?(?P<bal>[\d,.]+)\((?P<date>\d{2}-\d{2}-\d{4}) (?P<time>[\d:]+)\).*'), "EXPENSE", "ATM"),
 ("SBI_ATM_WITHDRAWN", "State Bank of India", M(r'Dear SBI Customer, Rs\.? ?'+A+r' withdrawn at (?P<cp>\w+ ATM \S+) from A/c ?X*(?P<acct>\d+) on (?P<date>\d{2}[A-Za-z]{3}\d{2}) Transaction Number (?P<ref>\d+)\. Available Balance Rs\.? ?(?P<bal>[\d,.]+)\..*'), "EXPENSE", "ATM"),
 ("SBI_UPI_CREDIT_NARR", "State Bank of India", M(r'Your A/C X*(?P<acct>\d+) has credit for (?P<narr>UPI/\w+/(?P<ref>\d+)/\S*) of Rs\.? ?'+A+r' on (?P<date>\d{2}/\d{2}/\d{2})\. Avl Bal Rs\.? ?(?P<bal>[\d,.]+)\.?-SBI'), "INCOME", "UPI"),
 ("SBI_CASH_DEPOSIT", "State Bank of India", M(r'Your A/C X*(?P<acct>\d+) Credited INR '+A+r' on (?P<date>\d{2}/\d{2}/\d{2}) -(?P<cp>Deposit of Cash at \S+ CDM)\. Avl Bal INR (?P<bal>[\d,.]+)-SBI'), "INCOME", "CASH"),
 ("SBI_SBCOLLECT", "State Bank of India", M(r'Dear Customer, SBCollect Txn (?P<ref>\w+) dtd (?P<date>\d{6}) Rs\.? ?'+A+r' for (?P<cp>.+?) is successful\. -SBI'), "EXPENSE", "NETBANKING"),
]
NONTXN = [
 ("otp", re.compile(r'\bOTP\b|one.time password|verification code', re.I)),
 ("pending_timeout", re.compile(r'has timed out|status in transaction', re.I)),
 ("transfer_confirmation", re.compile(r'money transfer Txn No .* has been credited to', re.I)),
 ("mandate_or_emi", re.compile(r'Mandate is successfully created|AutoPay Active|converted to \d+ months EMI|Card Tokenised', re.I)),
 ("collect_request", re.compile(r'has requested money|requested money from you|collect request', re.I)),
 ("service_alert", re.compile(r'logging in|login|logged in|E-Mail|UPI Registration|Process Initiated|free transactions at|other Bank ATM|salary A/c|PMSBY|PMJJBY|KYC|nominee|mobile number|maintenance|unavailable|regret|Welcome|Registered|Registration|Confirmation!|\bPIN\b|MPIN|IPIN|password|payee|Aadhaar|application|Birthday|Tip|Reward Points|Amount Due|balance enquiry|Undelivered|Request Processed|Updated:|usage limits|limit:|Third Party Funds|Cardmember, Pls|linking your account|share this code|Thank you for txn|Thanks for being|Fund Tfr facility|Use \d+ to register|policy on unauthorized|Voice Calls|PhoneBanker|Xpressway|Internet Banking|mobile banking|RuPay insurance|chargeable|PAN linking|salary account|Credit Card member|YONO|Atal Pension|Say hello|NPS|discount|txns on Non', re.I)),
 ("rbi_advisory", re.compile(r'-RBI\b|RBI Says|RBIsays|Beware|Scammers|Never install|cyber fraud|^[^\x00-\x7f]', re.I)),
 ("failed", re.compile(r'\b(failed|declined|unsuccessful)\b', re.I)),
 ("reminder_due", re.compile(r'\bis due\b|due on|due date|will be debited|reminder|statement', re.I)),
 ("promo", re.compile(r'\boffer|upto rs|pre-?approved|\bloan\b|voucher|apply now|T&C|lifetime free|cashback|congrat|% OFF|CashPoints|\bearn\b|click|download', re.I)),
]

def iso(d, t=None):
    for f in ("%d/%b/%Y", "%d%m%y", "%d/%m/%Y", "%d/%m/%y", "%d-%m-%y", "%d-%m-%Y", "%Y-%m-%d", "%d%b%y", "%Y:%m:%d"):
        try: x = datetime.datetime.strptime(d, f).date().isoformat(); break
        except ValueError: x = None
    if x and t:
        for f in ("%H:%M:%S", "%I:%M:%S %p"):
            try: return x + "T" + datetime.datetime.strptime(t, f).strftime("%H:%M:%S")
            except ValueError: pass
    return x

def structure(r):
    s = re.sub(r'\s+', ' ', r["body"]).strip()
    base = dict(file=r["file"], sms_id=r["sms_id"], sms_dt=r["dt"], sender=r["sender"], bank_export=r["bank"])
    for tid, bank, rx, typ, ch in T:
        m = rx.fullmatch(s)
        if not m: continue
        g = {k: v for k, v in m.groupdict().items() if v is not None}
        typ2, ch2, ref, cp, vpa = typ, ch, g.get("ref"), g.get("cp"), g.get("vpa")
        narr = g.get("narr", "")
        if tid == "IOB_SB_DRCR":
            typ2 = "EXPENSE" if g["dir"].lower() == "debited" else "INCOME"
            u = re.search(r'UPI/(\d+)', narr)
            ch2 = "UPI" if u else ("ATM" if "ATM" in narr.upper() else None)
            ref = u.group(1) if u else None          # IOB prints only first 6 digits of the RRN
            cp = None                                # trailing text is the home branch, not a payee
        if tid == "BOB_TRANSFERRED" or tid == "BOB_CREDITED_THRU":
            u = re.search(r'UPI/(\d+)', narr); ch2 = "UPI" if u else None; ref = u.group(1) if u else None
            if not u and tid == "BOB_TRANSFERRED": cp = narr
        if tid == "IOB_UPI_CREDITED":
            mm = re.match(r'(.+?)-([\w.\-]+[@!][\w]+)$', cp.strip())
            if mm: cp, vpa = mm.group(1), mm.group(2).replace("!", "@")
        if tid == "HDFC_DEPOSIT":
            cp = narr; ch2 = "NEFT" if "NEFT" in narr.upper() else ("SALARY" if "SALARY" in narr.upper() else None)
        if tid == "IOB_NETBANKING": cp = narr
        if tid == "SBI_UPI_CREDIT2" and not (cp or "").strip(): cp = None
        if cp and "@" in cp and not vpa: vpa, cp = cp, None
        if tid == "IOB_PAYEE_DEBIT":
            ch2 = "ATM" if "ATM" in (cp or "").upper() else "UPI"
        return {**base, "is_transaction": True, "non_txn_reason": None, "template": tid,
            "amount": str(amt(g["amt"])), "type": typ2, "merchant": re.sub(r'\s+', ' ', cp).strip() if cp else None,
            "vpa": vpa, "reference": ref, "ref_partial": tid == "IOB_SB_DRCR" and ref is not None,
            "accountLast4": g.get("acct", "")[-4:] or None, "balance": str(amt(g["bal"])) if g.get("bal") else None,
            "available": str(amt(g["avl"])) if g.get("avl") else None, "creditLimit": str(amt(g["lim"])) if g.get("lim") else None, "bankName": bank,
            "isFromCard": tid in ("HDFC_CARD_SPENT", "HDFC_ATM_WITHDRAWN", "HDFC_CC_PAYMENT_CREDITED", "HDFC_CC_PAYMENT_RECEIVED"), "toAccount": g.get("to"), "currency": "INR", "channel": ch2, "txn_date": iso(g.get("date", ""), g.get("time")), "confidence": "template"}
    for reason, rx in NONTXN:
        if rx.search(s):
            return {**base, "is_transaction": False, "non_txn_reason": reason, "template": None, "confidence": "rule"}
    return {**base, "is_transaction": None, "non_txn_reason": None, "template": None, "confidence": "unmatched"}

if __name__ == "__main__":
    rows = load(sys.argv[2]); out = [structure(r) for r in rows]
    for o, r in zip(out, rows): o["body"] = r["body"]
    c = collections.Counter(o["template"] or (o["non_txn_reason"] and "NONTXN:" + o["non_txn_reason"]) or "UNMATCHED" for o in out)
    n = len(out)
    for k, v in c.most_common(): print(f"{v:5} {100*v/n:5.1f}%  {k}")
    json.dump(out, open(sys.argv[3], "w", encoding="utf-8"), ensure_ascii=False, indent=0, default=str)
