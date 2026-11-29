/// Port of `banks.py`: per-bank exact templates (full match on normalised text) + sender matching.
///
/// A template either matches the whole SMS exactly or not at all, so a bank's known formats are read with
/// certainty; anything else falls through to the filter and the generic extractor.
library;

import '../models/enums.dart';
import '../text/py.dart';

const _a = r'(?P<amt>\d[\d,]*(?:\.\d{1,3})?|\.\d{1,2})';
const _bal = r'(?P<bal>-?\d[\d,]*(?:\.\d{1,2})?)';

/// Mutable bag of captured fields, like the Python `dict` passed through post-processors.
typedef Groups = Map<String, Object?>;

class Template {
  Template(
    this.id,
    String pattern,
    this.type, [
    this.channel,
    this.post,
    this.isCard = false,
  ]) : regex = pyRe(pattern, i: true);

  final String id;
  final RegExp regex;

  /// null -> decided in [post].
  final TxnType? type;
  final String? channel;
  final Groups Function(Groups g)? post;
  final bool isCard;
}

class Bank {
  const Bank(this.name, this.senderCodes, [this.templates = const []]);

  final String name;

  /// Substrings of the DLT header core, e.g. "HDFCBK".
  final List<String> senderCodes;
  final List<Template> templates;

  bool canHandle(String core) => senderCodes.any(core.contains);
}

String? _s(Groups g, String k) => g[k] as String?;

// ---- post-processing helpers ----------------------------------------------------------------

final _upiDigits = RegExp(r'UPI/(\d+)');

Groups _upiRef(Groups g, [String key = 'narr']) {
  final m = _upiDigits.firstMatch(_s(g, key) ?? '');
  g['channel'] = m != null ? 'UPI' : g['channel'];
  g['ref'] = m != null ? m.group(1) : g['ref'];
  return g;
}

final _iobInner = RegExp(r'\s*[\[D]?\s*(.*?)\s*[\]Q]\s');

Groups _iobSb(Groups g) {
  g['type'] = _s(g, 'dir')!.toLowerCase() == 'debited'
      ? TxnType.expense
      : TxnType.income;
  final narr = _s(g, 'narr') ?? '';
  final m = _upiDigits.firstMatch(narr);
  if (m != null) {
    g['ref'] = m.group(1);
    g['ref_partial'] = true; // IOB prints only 6 digits
  } else {
    g['ref'] = null;
    g['ref_partial'] = false;
  }
  g['channel'] = m != null
      ? 'UPI'
      : (narr.toUpperCase().contains('ATM') ? 'ATM' : null);
  final inner = matchStart(_iobInner, '$narr ');
  if (m == null && inner != null && pyStrip(inner.group(1)!).isNotEmpty) {
    g['cp'] = pyStrip(
      inner.group(1)!,
    ); // charges, NEFT/IMPS narrations; the trailing text is the home branch
  }
  return g;
}

Groups _iobPayee(Groups g) {
  g['channel'] = (_s(g, 'cp') ?? '').toUpperCase().contains('ATM')
      ? 'ATM'
      : 'UPI';
  return g;
}

final _iobVpa = RegExp(r'(.+?)-([\w.\-]+[@!][\w]+)$');

Groups _iobUpiCredit(Groups g) {
  final m = matchStart(_iobVpa, pyStrip(_s(g, 'cp') ?? ''));
  if (m != null) {
    g['cp'] = m.group(1);
    g['vpa'] = m.group(2)!.replaceAll('!', '@');
  }
  return g;
}

Groups _bobTransferred(Groups g) {
  g = _upiRef(g);
  if (g['ref'] == null || g['ref'] == '') {
    g['cp'] = g['narr']; // e.g. DCCHG_-_ANNUALFE (card annual fee)
  }
  return g;
}

final _employer = RegExp(
  r'([A-Z][A-Z0-9 &.]+?(?:PRIVATE LIMITED|PVT LTD|LIMITED|LTD|LLP|TECHNOLOGIES|SOLUTIONS))',
  caseSensitive: false,
);

Groups _hdfcDeposit(Groups g) {
  final narr = _s(g, 'narr') ?? '';
  final up = narr.toUpperCase();
  g['channel'] = up.contains('NEFT')
      ? 'NEFT'
      : (up.contains('SALARY') || up.contains('STIPEND') ? 'SALARY' : null);
  final m = _employer.firstMatch(narr);
  g['cp'] = m != null ? pyStrip(m.group(1)!) : narr;
  return g;
}

Groups _emptyCp(Groups g) {
  if (pyStrip(_s(g, 'cp') ?? '').isEmpty) g['cp'] = null;
  return g;
}

// ---- banks ----------------------------------------------------------------------------------

final hdfc = Bank(
  'HDFC Bank',
  const ['HDFCBK', 'HDFCBN', 'HDFC'],
  [
    Template(
      'HDFC_UPI_SENT',
      'Sent Rs\\.? ?$_a From HDFC Bank A/C [*xX]*(?P<acct>\\d+) To (?P<cp>.+?) On (?P<date>\\d{2}/\\d{2}/\\d{2}) Ref (?P<ref>\\d+) Not You\\?.*',
      TxnType.expense,
      'UPI',
    ),
    Template(
      'HDFC_UPI_CREDIT',
      'Credit Alert! Rs\\.? ?$_a credited to HDFC Bank A/c X*(?P<acct>\\d+) on (?P<date>\\d{2}-\\d{2}-\\d{2}) from VPA (?P<vpa>\\S+) \\(UPI (?P<ref>\\d+)\\)',
      TxnType.income,
      'UPI',
    ),
    Template(
      'HDFC_CARD_SPENT',
      'Spent Rs\\.? ?$_a On HDFC Bank Card (?P<acct>\\d+) At \\.*(?P<cp>.+?)_? On (?P<date>\\d{4}-\\d{2}-\\d{2}):(?P<time>[\\d:]+)\\.? ?Not You\\?.*BLOCK (?P<card>P?CC|DC).*',
      TxnType.creditCard,
      'CARD',
      null,
      true,
    ),
    Template(
      'HDFC_ATM_WITHDRAWN',
      'Withdrawn Rs\\.? ?$_a From HDFC Bank Card x?(?P<acct>\\d+) At (?P<cp>.+?) On (?P<date>\\d{4}-\\d{2}-\\d{2}):(?P<time>[\\d:]+) Bal Rs\\.? ?$_bal Not You\\?.*',
      TxnType.expense,
      'ATM',
      null,
      true,
    ),
    Template(
      'HDFC_IMPS_SENT',
      'IMPS INR $_a sent from HDFC Bank A/c X*(?P<acct>\\d+) on (?P<date>\\d{2}-\\d{2}-\\d{2}) To A/c x*(?P<to>\\d+) Ref-? ?(?P<ref>\\d+) Not you\\?.*',
      TxnType.expense,
      'IMPS',
    ),
    Template(
      'HDFC_DEPOSIT',
      'Update! INR $_a deposited in HDFC Bank A/c X*(?P<acct>\\d+) on (?P<date>\\d{2}-[A-Z]{3}-\\d{2}) for (?P<narr>.+?)\\.? ?Avl bal:? INR $_bal\\..*',
      TxnType.income,
      null,
      _hdfcDeposit,
    ),
    Template(
      'HDFC_UPI_REVERSED',
      'HDFC Bank ?: Your UPI transaction of $_a has been reversed in your account due to technical problem \\(UPI Ref no\\.? (?P<ref>\\d+)\\)',
      TxnType.income,
      'UPI',
    ),
    Template(
      'HDFC_NEFT_DEDUCTED',
      'Amt Deducted! Rs\\.? ?$_a from your HDFC Bank A/c X*(?P<acct>\\d+) for NEFT transaction via HDFC Bank Online Banking.*',
      TxnType.expense,
      'NEFT',
    ),
    Template(
      'HDFC_PAID_CC_BILL',
      'Alert! Paid Rs\\.? ?$_a For: (?P<cp>Credit Card payment) From HDFC Bank A/c X*(?P<acct>\\d+) Via Online Banking\\.?',
      TxnType.expense,
      'NETBANKING',
    ),
    Template(
      'HDFC_CC_PAYMENT_CREDITED',
      'HDFC Bank Cardmember, Payment of Rs\\.? ?$_a was credited to your card ending (?P<acct>\\d+) on (?P<date>\\d{2}/[A-Z]{3}/\\d{4})\\.?',
      TxnType.income,
      'CARD',
      null,
      true,
    ),
    Template(
      'HDFC_CC_PAYMENT_RECEIVED',
      'DEAR HDFCBANK CARDMEMBER, PAYMENT OF Rs\\.? ?$_a RECEIVED TOWARDS YOUR CREDIT CARD ENDING WITH (?P<acct>\\d+) ON (?P<date>\\d{1,2}-\\d{1,2}-\\d{4})\\.? ?YOUR AVAILABLE LIMIT IS RS\\.? ?(?P<lim>[\\d,.]+)',
      TxnType.income,
      'CARD',
      null,
      true,
    ),
  ],
);

final iob = Bank(
  'Indian Overseas Bank',
  const ['IOBCHN', 'IOBBNK', 'IOBANK', 'IOB'],
  [
    Template(
      'IOB_SB_DRCR',
      'Rs\\. ?$_a (?P<dir>Debited|Credited) (?:to|from) SB-x*(?P<acct>\\d+) AcBal: ?$_bal CLRBal: ?(?P<clr>-?[\\d,.]+) (?P<narr>.*?) ?on (?P<date>\\d{2}-\\d{2}-\\d{4}) (?P<time>\\d{2}:\\d{2}:\\d{2})\\.IOB\\b.*',
      null,
      null,
      _iobSb,
    ),
    Template(
      'IOB_PAYEE_DEBIT',
      'Your a/c X*(?P<acct>\\d+) debited for payee (?P<cp>.+?) for Rs\\. ?$_a on (?P<date>\\d{4}-\\d{2}-\\d{2}), ref (?P<ref>\\d+)\\. ?If not you.*',
      TxnType.expense,
      null,
      _iobPayee,
    ),
    Template(
      'IOB_UPI_CREDITED',
      'Your a/c no\\. X*(?P<acct>\\d+) is credited by Rs\\. ?$_a on (?P<date>\\d{4}-\\d{2}-\\d{2}) (?P<time>\\d{2}(?::\\d{2}:\\d{2})?)[.\\d]*, from (?P<cp>.+?)\\(UPI Ref no (?P<ref>\\d+)\\)\\..*-IOB',
      TxnType.income,
      'UPI',
      _iobUpiCredit,
    ),
    Template(
      'IOB_NETBANKING',
      'You have done a (?P<cp>Transaction|Tax/Bill payment) (?:from|through) (?:your )?IOB internet banking on (?P<date>\\d{2}/\\d{2}/\\d{4}) for Rs\\. ?$_a from A/c no ?: ?\\d*x*(?P<acct>\\d+)\\..*',
      TxnType.expense,
      'NETBANKING',
    ),
    Template(
      'IOB_DEBITED_TOWARDS',
      'Your account has been debited towards X*(?P<acct>\\d+) for Rs\\. ?$_a on (?P<date>\\d{2}/\\d{2}/\\d{4})\\..*-IOB',
      TxnType.expense,
    ),
    Template(
      'IOB_IMPS_CREDITED',
      'Dear Customer, Your A/C:X*(?P<acct>\\d+) is credited by Rs\\. ?$_a on (?P<date>\\d{2}/\\d{2}/\\d{4}) from a/c X*(?P<cp>\\d+) \\(IMPS Ref id:(?P<ref>\\d+)\\).*',
      TxnType.income,
      'IMPS',
    ),
    Template(
      'IOB_UPI_LITE_TOPUP',
      'Dear Customer, UPI LITE has been enabled on \\w+ for a/c no\\.X*(?P<acct>\\d+) with successful top-up of Rs\\. ?$_a on (?P<date>\\d{4}-\\d{2}-\\d{2}), Ref No (?P<ref>\\d+)-IOB\\.',
      TxnType.transfer,
      'UPI_LITE',
    ),
  ],
);

final bob = Bank(
  'Bank of Baroda',
  const ['BOBTXN', 'BOBSMS', 'BOBUPI', 'BARODA', 'BOB'],
  [
    Template(
      'BOB_TRANSFERRED',
      'Rs\\.? ?$_a transferred from A/c \\.*X*(?P<acct>\\d+) to:(?P<narr>.+?)\\. Total Bal:Rs\\.? ?$_bal(?:CR|DR)\\. Avlbl Amt:Rs\\.? ?(?P<avl>[\\d,.]+)\\((?P<date>\\d{2}-\\d{2}-\\d{4}) (?P<time>[\\d:]+)\\) - Bank of Baroda',
      TxnType.expense,
      null,
      _bobTransferred,
    ),
    Template(
      'BOB_CREDITED_THRU',
      'Rs\\.? ?$_a Credited to A/c \\.*X*(?P<acct>\\d+) thru (?P<narr>\\S+?) by (?P<cp>.+?)\\. Total Bal:Rs\\.? ?$_bal(?:CR|DR)\\. Avlbl Amt:Rs\\.? ?(?P<avl>[\\d,.]+)\\((?P<date>\\d{2}-\\d{2}-\\d{4}) (?P<time>[\\d:]+)\\) - Bank of Baroda',
      TxnType.income,
      null,
      _upiRef,
    ),
    Template(
      'BOB_CREDITED_FROM',
      'Rs\\.? ?$_a Credited to A/c \\.*(?P<acct>\\d+) from:(?P<cp>\\S+?)\\. Total Bal:Rs\\.? ?${_bal}CR\\. Avlbl Amt:Rs\\.? ?(?P<avl>[\\d,.]+)\\((?P<date>\\d{2}-\\d{2}-\\d{4}) (?P<time>[\\d:]+)\\) - Bank of Baroda',
      TxnType.income,
    ),
    Template(
      'BOB_DEBITED_CREDITED_TO',
      'Rs\\.? ?$_a debited from A/C X*(?P<acct>\\d+) and credited to (?P<vpa>\\S+?) UPI Ref:? ?(?P<ref>\\d+)\\.? Not you\\?.*',
      TxnType.expense,
      'UPI',
    ),
    Template(
      'BOB_DR_CR',
      'Rs\\.? ?$_a Dr\\. from A/C X*(?P<acct>\\d+) and Cr\\. to (?P<vpa>\\S+?)\\.? Ref:? ?(?P<ref>\\d+)\\. AvlBal: ?Rs\\.? ?$_bal\\((?P<date>[\\d:]+) (?P<time>[\\d:]+)\\)\\. Not you\\?.*',
      TxnType.expense,
      'UPI',
    ),
    Template(
      'BOB_DEBITED_TRF',
      'Rs\\.? ?$_a debited from A/C X*(?P<acct>\\d+) and trf to (?P<vpa>\\S+?)\\.? Ref:? ?(?P<ref>\\d+)\\. Avl Bal: ?(?:Rs\\.? ?)?$_bal\\.? Not you\\?.*',
      TxnType.expense,
      'UPI',
    ),
    Template(
      'BOB_UPI_CREDITED',
      'Dear BOB UPI User[,:] your account is credited (?:with )?(?:(?:INR|Rs\\.?) ?)?$_a on (?:Date )?(?P<date>\\d{4}-\\d{2}-\\d{2}|\\d{2}-\\d{2}-\\d{4}) (?P<time>[\\d:]+(?: [AP]M)?) by UPI Ref No (?P<ref>\\d+)(?:;? ?AvlBal: ?(?:Rs\\.? ?)?$_bal)? - BOB',
      TxnType.income,
      'UPI',
    ),
    Template(
      'BOB_ATM_WITHDRAWN',
      'Rs\\.? ?$_a withdrawn from A/c \\.*(?P<acct>\\d+) at (?P<cp>ATM TID \\S+) Ref\\.(?P<ref>\\d+) Avlbl Amt:Rs\\.? ?$_bal\\((?P<date>\\d{2}-\\d{2}-\\d{4}) (?P<time>[\\d:]+)\\).*',
      TxnType.expense,
      'ATM',
    ),
  ],
);

final sbi = Bank(
  'State Bank of India',
  const [
    'SBIUPI',
    'SBIINB',
    'SBIBNK',
    'SBIBK',
    'SBICRD',
    'ATMSBI',
    'SBIPSG',
    'SBYONO',
    'CBSSBI',
    'SBI',
  ],
  [
    Template(
      'SBI_UPI_DEBIT',
      'Dear UPI user A/C X*(?P<acct>\\d+) debited by $_a on date (?P<date>\\d{2}[A-Za-z]{3}\\d{2}) trf to (?P<cp>.+?) Refno (?P<ref>\\d+)\\.? ?If not u\\?.*',
      TxnType.expense,
      'UPI',
    ),
    Template(
      'SBI_UPI_CREDIT',
      'Dear SBI User, your A/c X*(?P<acct>\\d+)-credited by Rs\\.? ?$_a on (?P<date>\\d{2}[A-Za-z]{3}\\d{2}) transfer from (?P<cp>.+?) Ref No (?P<ref>\\d+) -SBI',
      TxnType.income,
      'UPI',
    ),
    Template(
      'SBI_UPI_CREDIT2',
      'Dear SBI UPI User, ur A/c ?X*(?P<acct>\\d+) credited by Rs\\.? ?$_a on (?P<date>\\d{2}[A-Za-z]{3}\\d{2}) by (?P<cp>.*?) ?\\(Ref no (?P<ref>\\d+)\\)',
      TxnType.income,
      'UPI',
      _emptyCp,
    ),
    Template(
      'SBI_ATM_WITHDRAWN',
      'Dear SBI Customer, Rs\\.? ?$_a withdrawn at (?P<cp>\\w+ ATM \\S+) from A/c ?X*(?P<acct>\\d+) on (?P<date>\\d{2}[A-Za-z]{3}\\d{2}) Transaction Number (?P<ref>\\d+)\\. Available Balance Rs\\.? ?$_bal\\..*',
      TxnType.expense,
      'ATM',
    ),
    Template(
      'SBI_UPI_CREDIT_NARR',
      'Your A/C X*(?P<acct>\\d+) has credit for (?P<narr>UPI/\\w+/(?P<ref>\\d+)/\\S*) of Rs\\.? ?$_a on (?P<date>\\d{2}/\\d{2}/\\d{2})\\. Avl Bal Rs\\.? ?$_bal\\.?-SBI',
      TxnType.income,
      'UPI',
    ),
    Template(
      'SBI_CASH_DEPOSIT',
      'Your A/C X*(?P<acct>\\d+) Credited INR $_a on (?P<date>\\d{2}/\\d{2}/\\d{2}) -(?P<cp>Deposit of Cash at \\S+ CDM)\\. Avl Bal INR $_bal-SBI',
      TxnType.income,
      'CASH',
    ),
    Template(
      'SBI_SBCOLLECT',
      'Dear Customer, SBCollect Txn (?P<ref>\\w+) dtd (?P<date>\\d{6}) Rs\\.? ?$_a for (?P<cp>.+?) is successful\\. -SBI',
      TxnType.expense,
      'NETBANKING',
    ),
  ],
);

/// Banks with no dedicated templates yet: handled by the generic extractor.
const genericBanks = [
  Bank('Axis Bank', ['AXISBK', 'AXISBN', 'AXISB', 'AXISMR']),
  Bank('ICICI Bank', ['ICICIB', 'ICICIT', 'ICICI']),
  Bank('Kotak Bank', ['KOTAKB', 'KOTAKM', 'KOTAK', 'KBANKT']),
  Bank('Canara Bank', ['CANBNK', 'CANARA', 'CNRBNK']),
  Bank('Punjab National Bank', ['PUNBNK', 'PNBSMS', 'PNBBNK', 'PNB']),
  Bank('Union Bank of India', ['UNIONB', 'UBOI', 'UBIBNK']),
  Bank('Yes Bank', ['YESBNK', 'YESBK']),
  Bank('IDFC First Bank', ['IDFCFB', 'IDFCBK', 'IDFC']),
  Bank('IndusInd Bank', ['INDUSB', 'INDUSL']),
  Bank('Federal Bank', ['FEDBNK', 'FEDFIB']),
  Bank('Indian Bank', ['INDBNK', 'INDIAN']),
  Bank('Central Bank of India', ['CBOI', 'CENTBK']),
  Bank('Bank of India', ['BOIIND', 'BOITXN']),
  Bank('Paytm Payments Bank', ['PAYTMB', 'PYTMBK', 'PAYTM']),
  Bank('Airtel Payments Bank', ['AIRBNK', 'AIRTEL']),
  Bank('AU Small Finance Bank', ['AUBANK', 'AUSFB']),
  Bank('South Indian Bank', ['SIBSMS', 'SIBANK']),
  Bank('Karur Vysya Bank', ['KVBANK']),
  Bank('City Union Bank', ['CUBANK']),
  Bank('Tamilnad Mercantile Bank', ['TMBANK', 'TMBNET']),
  Bank('UCO Bank', ['UCOBNK']),
  Bank('IDBI Bank', ['IDBIBK']),
  Bank('RBL Bank', ['RBLBNK']),
];

/// Order matters only for overlapping codes: specific before broad ("IOBCHN" before "IOB").
final List<Bank> registry = [hdfc, iob, bob, sbi, ...genericBanks];

const advisorySenders = ['RBISAY', 'RBIBNK', 'RBI'];

/// Group companies of banks (insurers, brokers, AMCs) share the brand prefix but are NOT bank accounts.
final nonBankSenders = RegExp(
  r'^(?:HDFC(?:LI|LIF|LF|ER|ERG|ERGO|SE|SEC|MF|AMC|PEN)|SBI(?:LIF|LIFE|MF|GEN|GI|CAP|SEC)|KOTAK(?:S|L|LI|MF|SEC|GI)|'
  r'ICICI(?:L|LO|LOM|P|PRU|PR|S|SEC|MF|DR)|AXIS(?:MF|SEC|MAX)|TATA(?:AIA|AIG|MF)|BAJAJ(?:AL|AZ|FN)|LIC(?:IND|HFL)?)$',
);
