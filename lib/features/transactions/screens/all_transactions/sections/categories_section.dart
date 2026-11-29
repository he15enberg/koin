import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/core/categories.dart';
import 'package:koin/features/transactions/controllers/all_transactions_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

/// Spend per category for the selected month (totals come from SQL).
class KCategoriesSection extends StatelessWidget {
  const KCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AllTransactionsController.instance;
    final isDark = HelperFunctions.isDarkMode(context);

    return Obx(() {
      final cats = controller.spendCategories;
      if (cats.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: Text('No spends this month')),
        );
      }
      final total = cats.fold<int>(0, (sum, c) => sum + c.totalMinor);

      return Column(
        children: [
          Container(
            height: HelperFunctions.screenHeight() * 0.25,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        for (final c in cats)
                          PieChartSectionData(
                            value: c.totalMinor.toDouble(),
                            color: AppCategories.of(c.category).color,
                            radius: 30,
                            showTitle: false,
                          ),
                      ],
                      centerSpaceRadius: 50,
                      sectionsSpace: 0,
                      startDegreeOffset: -90,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final c in cats)
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppCategories.of(c.category).color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${c.category} ${(c.totalMinor / total * 100).toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.labelMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final c in cats)
            Container(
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
                  KSimpleCircularIconButton(
                    iconsize: 20,
                    padding: 7,
                    backgroundColor: AppCategories.of(c.category).color,
                    icon: AppCategories.of(c.category).icon,
                    iconColor: Colors.white,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.category,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          '${c.count} spend${c.count == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.money(c.totalMinor),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        'Set Budget >',
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(color: AppColors.success),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}
