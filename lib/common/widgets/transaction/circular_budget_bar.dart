import 'package:dashed_circular_progress_bar/dashed_circular_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/features/home/controllers/home_controller.dart';
import 'package:koin/features/transactions/controllers/transaction_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/constants/sizes.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

class KCircularBudgetProgress extends StatelessWidget {
  const KCircularBudgetProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    final transactionController = TransactionController.instance;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.defaultSpace),
      child: Column(
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Spent in ',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextSpan(
                  text: DateFormat('MMMM').format(DateTime.now()),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 15.0),
          SizedBox(
            height: HelperFunctions.screenHeight() * 0.2,
            width: HelperFunctions.screenWidth(),
            child: DashedCircularProgressBar.aspectRatio(
              aspectRatio: 1, // width ÷ height

              valueNotifier: HomeController.valueNotifier,
              progress: 75,
              startAngle: 0, // Start from top
              sweepAngle: 360, // Full circle
              foregroundColor: AppColors.primary,
              backgroundColor: isDark ? AppColors.darkestGrey : AppColors.grey,
              foregroundStrokeWidth: 10,
              backgroundStrokeWidth: 10,

              animation: true,
              seekSize: 5,
              seekColor: const Color(0xffeeeeee),

              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        const KSimpleCircularIconButton(
                          icon: Icons.arrow_outward,
                          iconsize: 17.5,
                        ),
                        const SizedBox(height: 5),
                        Obx(
                          () => Text(
                            Formatters.money(
                              transactionController.monthSpendMinor,
                            ),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Obx(
                  () => Text(
                    'Income (${DateFormat('MMM').format(DateTime(transactionController.lastMonth.year, transactionController.lastMonth.month))})\n'
                    '${Formatters.money(transactionController.lastMonthTotals.value.creditMinor)}',
                    textAlign: TextAlign.center,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: isDark ? AppColors.darkerGrey : AppColors.grey,
                ),
                const Text('Set monthly\nbudget'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
