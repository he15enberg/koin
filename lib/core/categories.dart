import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

/// One of Koin's 25 default categories (names match the engine's output exactly).
class AppCategory {
  const AppCategory(
    this.name,
    this.icon,
    this.color, {
    this.isDebit = true,
    this.countsAsIncome = false,
  });

  final String name;
  final IconData icon;
  final Color color;

  /// Debit (spend) category, else credit (money in).
  final bool isDebit;

  /// Credits that are real income (salary, business, interest, deposits), not refunds or transfers.
  final bool countsAsIncome;
}

/// The category registry. Lookups are by the shown category name.
abstract final class AppCategories {
  static const debit = <AppCategory>[
    AppCategory('Bills', Iconsax.receipt, Color(0xFF2196F3)),
    AppCategory('EMI', Iconsax.card, Color(0xFF9C27B0)),
    AppCategory('Entertainment', Iconsax.music_play, Color(0xFFE91E63)),
    AppCategory('Food & Drinks', Iconsax.cup, Color(0xFFFF5722)),
    AppCategory('Fuel', Iconsax.gas_station, Color(0xFF607D8B)),
    AppCategory('Groceries', Iconsax.shopping_cart, Color(0xFF4CAF50)),
    AppCategory('Health', Iconsax.health, Color(0xFFFF9800)),
    AppCategory('Investment', Iconsax.chart_2, Color(0xFF3F51B5)),
    AppCategory('Other', Iconsax.information, Color(0xFF9E9E9E)),
    AppCategory('Shopping', Iconsax.bag_2, Color(0xFFD81B60)),
    AppCategory('Transfer', Iconsax.arrow_swap_horizontal, Color(0xFF00BCD4)),
    AppCategory('Travel', Iconsax.airplane, Color(0xFF795548)),
  ];

  static const credit = <AppCategory>[
    AppCategory('Rewards', Iconsax.award, Color(0xFFFFC107), isDebit: false),
    AppCategory(
      'Refund',
      Iconsax.refresh_circle,
      Color(0xFF26A69A),
      isDebit: false,
    ),
    AppCategory(
      'Interest',
      Iconsax.percentage_circle,
      Color(0xFFFFA726),
      isDebit: false,
      countsAsIncome: true,
    ),
    AppCategory('Credit', Iconsax.card_add, Color(0xFF009688), isDebit: false),
    AppCategory(
      'A/C Transfer',
      Iconsax.arrow_swap,
      Color(0xFF00ACC1),
      isDebit: false,
    ),
    AppCategory('Loan', Iconsax.money_send, Color(0xFFF4511E), isDebit: false),
    AppCategory(
      'Business',
      Iconsax.buildings_2,
      Color(0xFF673AB7),
      isDebit: false,
      countsAsIncome: true,
    ),
    AppCategory(
      'Bill Payment',
      Iconsax.receipt_edit,
      Color(0xFF1E88E5),
      isDebit: false,
    ),
    AppCategory(
      'Bank Deposit',
      Iconsax.wallet_add,
      Color(0xFF43A047),
      isDebit: false,
      countsAsIncome: true,
    ),
    AppCategory(
      'Recharge',
      Iconsax.flash_circle,
      Color(0xFF8BC34A),
      isDebit: false,
    ),
    AppCategory(
      'Investment',
      Iconsax.chart_2,
      Color(0xFF3F51B5),
      isDebit: false,
    ),
    AppCategory(
      'Salary',
      Iconsax.money_4,
      Color(0xFF2E7D32),
      isDebit: false,
      countsAsIncome: true,
    ),
    AppCategory(
      'Reimbursement',
      Iconsax.money_recive,
      Color(0xFF8E24AA),
      isDebit: false,
    ),
  ];

  static const unknown = AppCategory(
    'Other',
    Iconsax.information,
    Color(0xFF9E9E9E),
  );

  static final _debitByName = {for (final c in debit) c.name: c};
  static final _creditByName = {for (final c in credit) c.name: c};

  /// The category for [name], looked up on the matching side first.
  static AppCategory of(String? name, {bool isDebit = true}) {
    if (name == null) return unknown;
    return (isDebit
            ? _debitByName[name] ?? _creditByName[name]
            : _creditByName[name] ?? _debitByName[name]) ??
        unknown;
  }
}
