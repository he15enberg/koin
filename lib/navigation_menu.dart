import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:koin/common/widgets/charts/monthly_bar_chart.dart';
import 'package:koin/common/widgets/dummy_screen.dart';
import 'package:koin/features/home/screens/home.dart';
import 'package:koin/features/profile/screens/profile.dart';
import 'package:koin/features/transactions/controllers/transaction_controller.dart';

import 'utils/constants/colors.dart';
import 'utils/helpers/helper_functions.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    final dark = HelperFunctions.isDarkMode(context);
    return Scaffold(
      //Body
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
      //Bottom navigation
      bottomNavigationBar: Obx(
        () => NavigationBar(
          height: 80.0,
          elevation: 0.0,
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) {
            controller.selectedIndex.value = index;
          },
          backgroundColor: dark ? AppColors.black : Colors.white,
          indicatorColor: dark
              ? AppColors.white.withValues(alpha: 0.1)
              : AppColors.black.withValues(alpha: 0.1),
          destinations: const [
            NavigationDestination(icon: Icon(Iconsax.home), label: 'Home'),
            NavigationDestination(icon: Icon(Iconsax.chart), label: 'Trends'),
            NavigationDestination(
              icon: Icon(Iconsax.element_3),
              label: 'Categories',
            ),
            NavigationDestination(icon: Icon(Iconsax.user), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class NavigationController extends GetxController {
  static NavigationController get instance => Get.find();
  final Rx<int> selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    Get.put(TransactionController());
  }

  final screens = [
    const HomeScreen(),
    Obx(
      () => MonthlyBarChart(
        data: [
          for (final m in TransactionController.instance.months.reversed)
            {
              'month': DateFormat(
                'MMM',
              ).format(DateTime(m.month.year, m.month.month)),
              'amount': m.debitMinor / 100,
            },
        ],
      ),
    ),
    const DummyScreen(),
    const ProfileScreen(),
  ];
}
