import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/features/transactions/controllers/all_transactions_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

/// Spend per payee for the selected month, most visited first (totals come from SQL).
class KMerchantSection extends StatelessWidget {
  const KMerchantSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AllTransactionsController.instance;
    final isDark = HelperFunctions.isDarkMode(context);

    return Obx(() {
      final payees = controller.payeeTotals.toList();
      if (payees.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: Text('No spends this month')),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: payees.length,
        itemBuilder: (context, index) {
          final p = payees[index];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.dark : Colors.white,
              border: Border.all(
                color: isDark ? AppColors.darkestGrey : AppColors.grey,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              spacing: 7.5,
              children: [
                const KSimpleCircularIconButton(
                  iconsize: 20,
                  padding: 7,
                  backgroundColor: AppColors.primary,
                  icon: Iconsax.shop,
                  iconColor: Colors.white,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        '${p.count} spend${p.count == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                Text(
                  Formatters.money(p.totalMinor),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
