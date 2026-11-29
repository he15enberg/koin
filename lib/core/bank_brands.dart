import 'package:flutter/material.dart';

/// Logo and colours for a bank, keyed by the engine's bank name.
class BankBrand {
  const BankBrand(this.logo, this.color, this.lightColor);

  final String logo;
  final Color color;
  final Color lightColor;
}

/// Bank name (as the engine reports it) -> brand. Moved out of the old SMS engine's bank directory.
abstract final class BankBrands {
  static const _byName = <String, BankBrand>{
    'State Bank of India': BankBrand(
      'assets/logos/State Bank of India.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'HDFC Bank': BankBrand(
      'assets/logos/HDFC Bank.png',
      Color(0xFFED232A),
      Color(0xFFF6B1B4),
    ),
    'ICICI Bank': BankBrand(
      'assets/logos/ICICI Bank.png',
      Color(0xFFB02A30),
      Color(0xFFD89598),
    ),
    'Axis Bank': BankBrand(
      'assets/logos/Axis bank.png',
      Color(0xFFAE275F),
      Color(0xFFD793AF),
    ),
    'Punjab National Bank': BankBrand(
      'assets/logos/Punjab National Bank.png',
      Color(0xFF0066CC),
      Color(0xFFB3D1F0),
    ),
    'Kotak Mahindra Bank': BankBrand(
      'assets/logos/Kotak Mahindra Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Bank of Baroda': BankBrand(
      'assets/logos/Bank of Baroda.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Canara Bank': BankBrand(
      'assets/logos/Canara Bank.png',
      Color(0xFFFF6600),
      Color(0xFFFFCC99),
    ),
    'Union Bank': BankBrand(
      'assets/logos/Union Bank.png',
      Color(0xFF0066CC),
      Color(0xFFB3D1F0),
    ),
    'IDFC Bank': BankBrand(
      'assets/logos/IDFC Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Indian Overseas Bank': BankBrand(
      'assets/logos/Indian Overseas Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Yes Bank': BankBrand(
      'assets/logos/Yes Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'IndusInd Bank': BankBrand(
      'assets/logos/Induslnd Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Federal Bank': BankBrand(
      'assets/logos/Federal Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'CSB Bank': BankBrand(
      'assets/logos/CSB Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Airtel Payments Bank': BankBrand(
      'assets/logos/Airtel Payments Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Paytm Payments Bank': BankBrand(
      'assets/logos/Paytm Payments Bank.png',
      Color(0xFF00BAF2),
      Color(0xFFB3EAF9),
    ),
    'DBS Bank': BankBrand(
      'assets/logos/DBS Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'AU Small Finance Bank': BankBrand(
      'assets/logos/AU Small Finance Bank.png',
      Color(0xFFFF6600),
      Color(0xFFFFCC99),
    ),
    'Ujjivan Small Finance Bank': BankBrand(
      'assets/logos/Ujjivan Small Finance Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'DCB Bank': BankBrand(
      'assets/logos/DCB Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'RBL Bank': BankBrand(
      'assets/logos/RBL Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Tamilnad Mercantile Bank': BankBrand(
      'assets/logos/Tamilnad Mercantile Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'City Union Bank': BankBrand(
      'assets/logos/City Union Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Karnataka Bank': BankBrand(
      'assets/logos/Karnataka Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Bank of Maharashtra': BankBrand(
      'assets/logos/Bank of Maharastra.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'SBI Card': BankBrand(
      'assets/logos/State Bank of India.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Bank of India': BankBrand(
      'assets/logos/Bank of India.png',
      Color(0xFF017DC7),
      Color(0xFFB3D6F0),
    ),
    'Central Bank of India': BankBrand(
      'assets/logos/Central Bank of India.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Indian Bank': BankBrand(
      'assets/logos/Indian Bank.png',
      Color(0xFF183883),
      Color(0xFFB3C1E5),
    ),
    'UCO Bank': BankBrand(
      'assets/logos/UCO Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'ABN AMRO': BankBrand(
      'assets/logos/ABN AMRO.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Abu Dhabi Commercial Bank': BankBrand(
      'assets/logos/Abu Dhabi Commercial Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'American Express': BankBrand(
      'assets/logos/American Express.png',
      Color(0xFF016FD0),
      Color(0xFFB3D1F0),
    ),
    'Australia and New Zealand Banking Group': BankBrand(
      'assets/logos/Australia and New Zealand Banking Group.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Bandhan Bank': BankBrand(
      'assets/logos/Bandhan Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Bank Maybank Indonesia': BankBrand(
      'assets/logos/Bank Maybank Indonesia.png',
      Color(0xFFFFCC00),
      Color(0xFFFFF199),
    ),
    'Bank of America': BankBrand(
      'assets/logos/Bank of America.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Bank of Bahrain and Kuwait': BankBrand(
      'assets/logos/Bank of Bahrain and Kuwait.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Bank of Ceylon': BankBrand(
      'assets/logos/Bank of Ceylon.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Bank of China': BankBrand(
      'assets/logos/Bank of China.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Barclays Bank': BankBrand(
      'assets/logos/Barclays Bank.png',
      Color(0xFF00AFE9),
      Color(0xFFB3E8F8),
    ),
    'BNP Paribas': BankBrand(
      'assets/logos/BNP Paribas.png',
      Color(0xFF00774A),
      Color(0xFFB3D1C2),
    ),
    'Citi Bank': BankBrand(
      'assets/logos/Citi Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Credit Suisse': BankBrand(
      'assets/logos/Credit Suisse.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Crédit Agricole Corporate and Investment Bank': BankBrand(
      'assets/logos/Crédit Agricole Corporate and Investment Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Deutsche Bank': BankBrand(
      'assets/logos/Deutsche Bank.png',
      Color(0xFF00008D),
      Color(0xFFB3B3E5),
    ),
    'Dhanlaxmi Bank': BankBrand(
      'assets/logos/Dhanlaxmi Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Doha Bank': BankBrand(
      'assets/logos/Doha Bank.png',
      Color(0xFF8B4513),
      Color(0xFFD4C4B3),
    ),
    'Emirates NBD': BankBrand(
      'assets/logos/Emirates NBD.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'ESAF Small Finance Bank Ltd': BankBrand(
      'assets/logos/ESAF Small Finance Bank Ltd.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'FINO Payments Bank': BankBrand(
      'assets/logos/FINO Payments Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'First Abu Dhabi Bank': BankBrand(
      'assets/logos/First Abu Dhabi Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'FirstRand Bank': BankBrand(
      'assets/logos/FirstRand Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Handelsbanken Bank': BankBrand(
      'assets/logos/Handelsbanken Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'HSBC Bank': BankBrand(
      'assets/logos/HSBC Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'IDBI Bank': BankBrand(
      'assets/logos/IDBI Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'India Post Payments Bank': BankBrand(
      'assets/logos/India Post Payments Bank.png',
      Color(0xFFFF6600),
      Color(0xFFFFCC99),
    ),
    'Industrial & Commercial Bank of China': BankBrand(
      'assets/logos/Industrial & Commercial Bank of China.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Industrial Bank of Korea': BankBrand(
      'assets/logos/Industrial Bank of Korea.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Jammu & Kashmir Bank': BankBrand(
      'assets/logos/Jammu & Kashmir Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'JPMorgan Chase': BankBrand(
      'assets/logos/JPMorgan Chase.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'KEB Hana Bank': BankBrand(
      'assets/logos/KEB Hana Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Kookmin Bank': BankBrand(
      'assets/logos/Kookmin Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Krung Thai Bank': BankBrand(
      'assets/logos/Krung Thai Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Mizuho Corporate Bank': BankBrand(
      'assets/logos/Mizuho Corporate Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'MUFG Bank': BankBrand(
      'assets/logos/MUFG Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Nainital Bank': BankBrand(
      'assets/logos/Nainital Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'NatWest Bank': BankBrand(
      'assets/logos/NatWest Bank.png',
      Color(0xFF662D91),
      Color(0xFFD1B3E5),
    ),
    'Punjab & Sind Bank': BankBrand(
      'assets/logos/Punjab & Sind Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Qatar National Bank': BankBrand(
      'assets/logos/Qatar National Bank.png',
      Color(0xFF662D91),
      Color(0xFFD1B3E5),
    ),
    'Rabobank': BankBrand(
      'assets/logos/Rabobank.png',
      Color(0xFFFF6600),
      Color(0xFFFFCC99),
    ),
    'SAXO Bank': BankBrand(
      'assets/logos/SAXO Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Sberbank': BankBrand(
      'assets/logos/Sberbank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Scotia Bank': BankBrand(
      'assets/logos/Scotia Bank.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Shinhan Bank': BankBrand(
      'assets/logos/Shinhan Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Société Générale': BankBrand(
      'assets/logos/Société Générale.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Sonali Bank': BankBrand(
      'assets/logos/Sonali Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'South Indian Bank': BankBrand(
      'assets/logos/South Indian Bank.png',
      Color(0xFFFFCC00),
      Color(0xFFFFF199),
    ),
    'Standard Chartered Bank': BankBrand(
      'assets/logos/Standard Chartered Bank.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'Sumitomo Mitsui Banking Corporation': BankBrand(
      'assets/logos/Sumitomo Mitsui Banking Corporation.png',
      Color(0xFF00A651),
      Color(0xFFB3E5C7),
    ),
    'United Overseas Bank': BankBrand(
      'assets/logos/United Overseas Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
    'Westpac': BankBrand(
      'assets/logos/Westpac.png',
      Color(0xFFED1C24),
      Color(0xFFF68E91),
    ),
    'Woori Bank': BankBrand(
      'assets/logos/Woori Bank.png',
      Color(0xFF1F4F99),
      Color(0xFFB3C6E7),
    ),
  };

  /// Engine names that differ from the logo set.
  static const _aliases = <String, String>{
    'Kotak Bank': 'Kotak Mahindra Bank',
    'Union Bank of India': 'Union Bank',
    'IDFC First Bank': 'IDFC Bank',
  };

  /// Brand for [bank], or null when we have no logo (show a generic bank icon).
  static BankBrand? of(String? bank) {
    if (bank == null) return null;
    return _byName[_aliases[bank] ?? bank] ?? _lower[bank.toLowerCase()];
  }

  static final _lower = {
    for (final e in _byName.entries) e.key.toLowerCase(): e.value,
  };
}
