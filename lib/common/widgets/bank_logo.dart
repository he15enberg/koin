import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/core/bank_brands.dart';

/// A bank's logo, or a generic bank icon when we have none.
class KBankLogo extends StatelessWidget {
  const KBankLogo({super.key, required this.bank, this.size = 30});

  final String? bank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = BankBrands.of(bank);
    if (brand == null) return Icon(Iconsax.bank, size: size);
    return Image.asset(
      brand.logo,
      height: size,
      width: size,
      fit: BoxFit.contain,
    );
  }
}
