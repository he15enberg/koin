import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/widgets/button/section_expand_button.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/common/widgets/button/utility_icon_button.dart';
import 'package:koin/core/categories.dart';
import 'package:koin/data/models/read_models.dart';
import 'package:koin/features/transactions/screens/all_transactions/all_transactions_screen.dart';
import 'package:koin/features/transactions/screens/transaction_screen.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

class KTransactionsListView extends StatelessWidget {
  const KTransactionsListView({
    super.key,
    this.itemCount,
    required this.transactions,
    required this.isLoading,
    this.isSectionExpandButtonNeeded = true,
  });
  final bool isSectionExpandButtonNeeded;

  /// Show at most this many rows.
  final int? itemCount;
  final List<TransactionView> transactions;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    final count = itemCount == null
        ? transactions.length
        : (itemCount! < transactions.length ? itemCount! : transactions.length);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Transactions',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: HelperFunctions.getThemeModeColor(),
                  ),
                ),
                const KUtilityIconButton(text: 'Add', icon: Iconsax.add_circle),
              ],
            ),
          ),

          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(15),
              child: Center(child: Text('No transactions found')),
            )
          else
            ListView.builder(
              itemCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final t = transactions[index];
                final category = AppCategories.of(
                  t.category,
                  isDebit: t.isDebit,
                );

                return GestureDetector(
                  onTap: () => Get.to(() => TransactionScreen(id: t.id)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 15,
                    ),
                    decoration: BoxDecoration(
                      border: index == count - 1
                          ? null
                          : Border(
                              bottom: BorderSide(
                                color: isDark
                                    ? AppColors.darkerGrey
                                    : AppColors.grey,
                              ),
                            ),
                    ),
                    child: Row(
                      children: [
                        KSimpleCircularIconButton(
                          padding: 5,
                          iconsize: 20,
                          icon: category.icon,
                          backgroundColor: category.color,
                          iconColor: Colors.white,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                            ),
                            child: Text(
                              t.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Text(
                                  Formatters.money(t.amountMinor),
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(width: 5),
                                KSimpleCircularIconButton(
                                  iconsize: 15,
                                  icon: t.isDebit
                                      ? Icons.north_east
                                      : Icons.south_west,
                                ),
                              ],
                            ),
                            Text(
                              Formatters.formatToShortDate(t.at),
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          if (isSectionExpandButtonNeeded)
            KSectionExpandButton(
              onTap: () => Get.to(() => const AllTransactionsScreen()),
            ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}
