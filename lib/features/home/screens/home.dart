import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/widgets/appbar/home_appbar.dart';
import 'package:koin/common/widgets/button/icon_button.dart';
import 'package:koin/common/widgets/transaction/circular_budget_bar.dart';
import 'package:koin/common/widgets/transaction/transactions_listview.dart';
import 'package:koin/features/home/screens/widgets/accounts.dart';
import 'package:koin/features/home/screens/widgets/dues_reminders.dart';
import 'package:koin/features/transactions/controllers/all_transactions_controller.dart';
import 'package:koin/features/transactions/controllers/transaction_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    final transactionController = TransactionController.instance;
    Get.put(
      AllTransactionsController(),
    ); // registers it for the Trends / Categories buttons

    return Scaffold(
      appBar: const KHomeAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            //Circular Progress Bar
            const KCircularBudgetProgress(),

            Divider(color: isDark ? AppColors.darkerGrey : AppColors.grey),
            //Transactions ListView
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        KIconButton(text: 'Trends', icon: Iconsax.chart_1),
                        KIconButton(
                          text: 'Categories',
                          icon: Iconsax.element_3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => KTransactionsListView(
                      itemCount: 5,
                      transactions:
                          transactionController.currentMonthTransactions,
                      isLoading: transactionController.isLoading.value,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const KDuesAndReminders(),
                  const SizedBox(height: 15),
                  const KAccounts(),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
