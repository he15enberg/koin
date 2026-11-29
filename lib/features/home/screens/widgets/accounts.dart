import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:koin/common/screens/bank_list_screen.dart';
import 'package:koin/common/widgets/bank_logo.dart';
import 'package:koin/core/bank_brands.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/features/transactions/controllers/transaction_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

/// Accounts and cards found in SMS, with the latest balance each reported.
class KAccounts extends StatelessWidget {
  const KAccounts({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    final controller = TransactionController.instance;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.dark
            : const Color.fromARGB(255, 250, 250, 250),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              children: [
                Text(
                  'Accounts',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: HelperFunctions.getThemeModeColor(),
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final accounts = controller.accounts.toList();
            if (accounts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 15),
                child: Text('No accounts found yet'),
              );
            }
            return SizedBox(
              height: 125,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: accounts.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => Get.to(() => const BankListScreen()),
                  child: _AccountCard(
                    account: accounts[index],
                    isDark: isDark,
                    isLast: index == accounts.length - 1,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 15),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.isDark,
    required this.isLast,
  });

  final AccountRow account;
  final bool isDark;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final brand = BankBrands.of(account.bank);
    final light = brand?.lightColor ?? AppColors.softGrey;
    final textTheme = Theme.of(context).textTheme;
    final balance = account.latestBalanceMinor ?? account.latestAvailableMinor;
    final asOf = account.balanceAsOf == null
        ? null
        : DateTime.tryParse(account.balanceAsOf!);

    return Container(
      width: 275,
      margin: EdgeInsets.only(left: 15, right: isLast ? 15 : 0),
      decoration: BoxDecoration(
        color: isDark ? const Color.fromARGB(255, 44, 44, 44) : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark ? light.withAlpha((0.75 * 255).toInt()) : light,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  KBankLogo(bank: account.bank, size: 36),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.displayName ?? account.bank,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge!.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'xx${account.accountLast4}',
                        style: textTheme.labelMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (asOf != null)
                    Text(
                      DateFormat('h:mm a · d MMM').format(asOf),
                      style: textTheme.labelMedium!.copyWith(fontSize: 11),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 2.5,
                    children: [
                      const Icon(Iconsax.wallet_3, size: 20),
                      Text(
                        balance == null ? '—' : Formatters.money(balance),
                        style: textTheme.labelLarge!.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
