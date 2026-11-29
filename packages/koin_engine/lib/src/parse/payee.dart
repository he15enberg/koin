/// Port of `payee.py`: clean payee display names, and whether the payee is a merchant or a person.
///
///     "BUNDL TECHNOLOGIES PVT LTD" -> ("Swiggy", merchant)        known legal entity -> brand
///     "swiggyupi@axb"              -> ("Swiggy", merchant)        VPA handle prefix
///     "M/S.TEST VENTURES"          -> ("Test Ventures", merchant)
///     "MR RAMESH KUMAR"            -> ("Ramesh Kumar", person)
///     "9876543210@ybl"             -> ("UPI •3210", person)
///     "paytmqr28100505@paytm"      -> ("Paytm QR merchant", merchant)
library;

import '../categorize/categorizer.dart' show debitIndex;
import '../models/enums.dart';
import '../text/py.dart';

/// Legal entity / handle prefix -> brand. Lower-case keys, matched whole-word or as a VPA prefix.
const brands = <String, String>{
  'bundl technologies': 'Swiggy',
  'swiggy': 'Swiggy',
  'instamart': 'Swiggy Instamart',
  'zomato': 'Zomato', //
  'eternal': 'Zomato',
  'blinkit': 'Blinkit',
  'grofers': 'Blinkit',
  'zepto': 'Zepto',
  'kiranakart': 'Zepto',
  'bigbasket': 'BigBasket',
  'supermarket grocery supplies': 'BigBasket',
  'dmart': 'DMart',
  'avenue supermarts': 'DMart',
  'jiomart': 'JioMart',
  'reliance retail': 'Reliance Retail',
  'amazon': 'Amazon',
  'amazon pay': 'Amazon Pay',
  'flipkart': 'Flipkart',
  'myntra': 'Myntra',
  'ajio': 'AJIO',
  'meesho': 'Meesho',
  'nykaa': 'Nykaa',
  'ani technologies': 'Ola',
  'olacabs': 'Ola',
  'uber': 'Uber',
  'rapido': 'Rapido',
  'roppen': 'Rapido',
  'irctc': 'IRCTC',
  'redbus': 'redBus',
  'abhibus': 'AbhiBus',
  'makemytrip': 'MakeMyTrip',
  'goibibo': 'Goibibo',
  'confirm ticket': 'ConfirmTkt',
  'confirmtkt': 'ConfirmTkt',
  'ixigo': 'ixigo',
  'indigo': 'IndiGo',
  'interglobe aviation': 'IndiGo',
  'bigtree entertainment': 'BookMyShow',
  'bookmyshow': 'BookMyShow',
  'netflix': 'Netflix',
  'spotify': 'Spotify',
  'hotstar': 'JioHotstar',
  'jiohotstar': 'JioHotstar',
  'google india digital': 'Google Play',
  'google play': 'Google Play',
  'google india': 'Google',
  'youtube': 'YouTube',
  'apple services': 'Apple',
  'euronetgpay': 'Google Pay recharge',
  'euronet': 'Euronet',
  'billdesktez': 'Google Pay bill payment',
  'billdesk': 'BillDesk',
  'airtel': 'Airtel',
  'bharti airtel': 'Airtel',
  'jio': 'Jio',
  'reliance jio': 'Jio',
  'vodafone idea': 'Vi',
  'bsnl': 'BSNL',
  'tneb': 'TNEB',
  'tangedco': 'TNEB',
  'bescom': 'BESCOM',
  'zerodha': 'Zerodha',
  'groww': 'Groww',
  'nextbillion': 'Groww',
  'upstox': 'Upstox',
  'cred': 'CRED',
  'dreamplug': 'CRED',
  'paytm': 'Paytm',
  'phonepe': 'PhonePe',
  'razorpay': 'Razorpay',
  'lic': 'LIC',
  'apollo pharmacy': 'Apollo Pharmacy',
  'medplus': 'MedPlus',
  'pharmeasy': 'PharmEasy',
  'netmeds': 'Netmeds',
  'tata 1mg': 'Tata 1mg',
  '1mg': 'Tata 1mg',
  'kfc': 'KFC',
  'mcdonalds': "McDonald's",
  'dominos': "Domino's",
  'jubilant foodworks': "Domino's",
  'starbucks': 'Starbucks',
  'zudio': 'Zudio',
  'trent': 'Trent',
  'decathlon': 'Decathlon',
  'croma': 'Croma',
  'lenskart': 'Lenskart',
  'urban company': 'Urban Company',
  'hpcl': 'HPCL',
  'bpcl': 'BPCL',
  'iocl': 'Indian Oil',
  'indian oil': 'Indian Oil',
  'shell': 'Shell',
  'tasmac': 'TASMAC',
  'cmrl': 'Chennai Metro',
  'bmrcl': 'Namma Metro',
  'dmrc': 'Delhi Metro',
};

final _brandKeysByLen = stableSorted(
  brands.keys,
  (a, b) => b.length.compareTo(a.length),
);
final _brandRx = RegExp(
  '(?<![a-z0-9])(${_brandKeysByLen.map(RegExp.escape).join('|')})(?![a-z0-9])',
);

final _legalSuffix = pyRe(
  r'[\s.,]+(?:p(?:vt|rivate)\.?\s*l(?:td|imited|imite|imit|imi|im|i)?\.?|ltd\.?|limited|limite|llp|l\s*l\s*p|'
  r'pvt|private|inc\.?)\s*$',
  i: true,
);
final _honorific = pyRe(
  r'^(?:m/s\.?|ms\.?|mr\.?|mrs\.?|miss|dr\.?)\s+|^m/s\.?',
  i: true,
);
final _businessHint = pyRe(
  r'\b(?:pvt|private|ltd|limited|llp|enterprises?|traders?|agenc(?:y|ies)|stores?|mart|supermarket|hotel|restaurant|cafe|'
  r'bakery|sweets|foods?|medicals?|pharmacy|hospital|clinic|fuels?|petro\w*|travels?|textiles?|silks?|services?|solutions|'
  r'technologies|ventures|industries|retail|shop|centre|center|bhavan|corporation|company|co|bank|trust|school|college|'
  r'academy|institute|electricals?|electronics|mobiles?|motors?|automobiles?|jewell?ers?|studio|labs?|diagnostics?)\b',
  i: true,
);
final _qrHandle = pyRe(
  r'^(?:paytmqr|q\d{6,}|bharatpe|gpay-\d|upi-?qr|mab\.|merchant|ombk\.|yespay\.)',
  i: true,
);
final _keepUpper = RegExp(
  r'^(?:[A-Z]{1,3}|[A-Z]\d+|\d+[A-Z]*)$',
); // KFC, HP, SBI, A2B, 70MM
const _smallWords = {
  'AND',
  'OF',
  'THE',
  'AT',
  'IN',
  'FOR',
  'ON',
  'TO',
  'BY',
  'SRI',
  'SREE',
  'NEW',
  'OLD',
  'BAR',
  'INN',
  'TEA',
  'SPA',
};

String _cap(String p) =>
    p.isEmpty ? p : p[0].toUpperCase() + p.substring(1).toLowerCase();

/// Title-case for display, keeping short acronyms (KFC, HP) upper-case.
String titleCase(String s) {
  final words = <String>[];
  for (final w in pySplit(s)) {
    if (_keepUpper.hasMatch(w) && pyIsUpper(w) && !_smallWords.contains(w)) {
      words.add(w);
    } else if (pyIsUpper(w) || pyIsLower(w)) {
      words.add(w.split('-').map(_cap).join('-'));
    } else {
      words.add(w);
    }
  }
  return words.join(' ');
}

/// Brand for any text containing a known brand / legal entity, else null.
String? brandOf(String text) {
  final m = _brandRx.firstMatch(text.toLowerCase());
  return m == null ? null : brands[m.group(1)];
}

final _nonShopChars = RegExp(r"[^a-z0-9&' ]+");

/// Any category keyword (shop / brand words, plurals, glued shop words) means a merchant.
bool _isShop(String text) {
  final t = text.toLowerCase().replaceAll(_nonShopChars, ' ');
  final hit =
      debitIndex.match(t) ??
      debitIndex.matchSuffix(t) ??
      debitIndex.matchVpa('${t.replaceAll(' ', '')}@x');
  return hit != null && hit != 'Transfer';
}

final _personShape = RegExp(r"^[A-Za-z][A-Za-z.' ]{1,60}$");
final _digit = RegExp(r'\d');

bool _looksLikePerson(String name) {
  final n = pyStrip(name);
  if (_businessHint.hasMatch(n) || _digit.hasMatch(n) || _isShop(n)) {
    return false;
  }
  final words = pySplit(n).length;
  return _personShape.hasMatch(n) && words >= 1 && words <= 6;
}

final _handleLike = RegExp(r'^[a-z0-9._\-]+$');
final _handleChars = RegExp(r'[._\d]');
final _cashDeposit = pyRe(r'\b(?:deposit of cash|cash deposit)\b', i: true);
final _ms = pyRe(r'm/s', i: true);
final _trailingNumber = RegExp(r'\s+\d{2,}$');
final _nonAlnum = RegExp('[^a-z0-9]');
final _nonDigit = RegExp(r'\D');
final _dashCount = RegExp(r'-\d+$');

/// Python `display_payee()`: (display name, merchant | person | unknown).
(String?, PayeeType) displayPayee(String? merchant, String? vpa) {
  if (merchant != null &&
      merchant.isNotEmpty &&
      !merchant.contains('@') &&
      _handleLike.hasMatch(pyStrip(merchant)) &&
      _handleChars.hasMatch(merchant)) {
    vpa =
        '${pyStrip(merchant)}@'; // a truncated UPI handle printed as the narration ("ramesh.kumar.c")
    merchant = null;
  }
  if (merchant != null && merchant.isNotEmpty) {
    final raw = stripChars(merchant.replaceAll(RegExp(r'\s+'), ' '), ' .,-_/');
    if (_cashDeposit.hasMatch(raw)) return ('Cash deposit', PayeeType.merchant);
    final brand =
        brandOf(raw) ??
        (vpa != null && vpa.isNotEmpty ? brandOf(vpa.split('@')[0]) : null);
    if (brand != null) return (brand, PayeeType.merchant);
    final hadMs = matchStart(_ms, raw) != null;
    var name = stripChars(raw.replaceFirst(_honorific, ''), ' .');
    for (var i = 0; i < 2; i++) {
      name = stripChars(name.replaceFirst(_legalSuffix, ''), ' .,');
    }
    final cut = pyStrip(
      name.replaceFirst(_trailingNumber, ''),
    ); // trailing store/terminal numbers
    name = cut.isEmpty ? name : cut;
    if (name.isEmpty) return (null, PayeeType.unknown);
    final kind = hadMs || _businessHint.hasMatch(raw)
        ? PayeeType.merchant
        : (_looksLikePerson(name) ? PayeeType.person : PayeeType.merchant);
    return (titleCase(name), kind);
  }
  if (vpa != null && vpa.isNotEmpty) {
    final at = vpa.indexOf('@');
    final handle = at < 0 ? vpa : vpa.substring(0, at);
    final psp = at < 0 ? '' : vpa.substring(at + 1);
    if (_qrHandle.hasMatch(handle)) {
      final h = handle.toLowerCase();
      final label = h.startsWith('paytmqr')
          ? 'Paytm QR'
          : (h.startsWith('bharatpe') ? 'BharatPe' : 'UPI QR');
      return ('$label merchant', PayeeType.merchant);
    }
    String? brand = brandOf(handle.toLowerCase().replaceAll(_nonAlnum, ' '));
    if (brand == null) {
      for (final k in _brandKeysByLen) {
        if (!k.contains(' ') &&
            k.length >= 4 &&
            handle.toLowerCase().startsWith(k)) {
          brand = brands[k];
          break;
        }
      }
    }
    if (brand != null) return (brand, PayeeType.merchant);
    final digits = handle.replaceAll(_nonDigit, '');
    if (digits.length >= 10 && digits.length >= handle.length - 3) {
      return ('UPI •${lastN(digits, 4)}', PayeeType.person);
    }
    final shown =
        handle.replaceFirst(_dashCount, '').toLowerCase() +
        (psp.isNotEmpty ? '@${psp.toLowerCase()}' : '');
    return (shown, _isShop(handle) ? PayeeType.merchant : PayeeType.person);
  }
  return (null, PayeeType.unknown);
}
