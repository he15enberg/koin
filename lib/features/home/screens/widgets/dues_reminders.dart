import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/repositories/bill_repository.dart';
import 'package:koin/features/transactions/controllers/transaction_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

/// Upcoming bills and dues read from SMS.
class KDuesAndReminders extends StatelessWidget {
  const KDuesAndReminders({super.key});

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
                  'Dues & Reminders',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: HelperFunctions.getThemeModeColor(),
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final bills = controller.upcomingBills.toList();
            if (bills.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 15),
                child: Text('No upcoming dues'),
              );
            }
            return SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: bills.length,
                itemBuilder: (context, index) => _BillCard(
                  bill: bills[index],
                  isDark: isDark,
                  isLast: index == bills.length - 1,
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

class _BillCard extends StatelessWidget {
  const _BillCard({
    required this.bill,
    required this.isDark,
    required this.isLast,
  });

  final BillRow bill;
  final bool isDark;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final due = bill.dueDate == null ? null : DateTime.tryParse(bill.dueDate!);
    final bills = Get.find<BillRepository>();

    return Container(
      width: 250,
      margin: EdgeInsets.only(left: 15, right: isLast ? 15 : 0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkerGrey : AppColors.grey,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(9),
              ),
              color: HelperFunctions.getPrimaryWithOpacity(opacity: 0.2),
            ),
            child: Row(
              spacing: 5,
              children: [
                const KSimpleCircularIconButton(
                  iconsize: 17.5,
                  icon: Iconsax.receipt,
                  backgroundColor: AppColors.primary,
                  iconColor: Colors.white,
                ),
                Text('Due', style: textTheme.bodyLarge),
                Text(
                  due == null ? 'No date' : DateFormat('d MMM yy').format(due),
                  style: textTheme.labelMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                spacing: 5,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bill.biller,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          Formatters.money(bill.amountDueMinor),
                          style: textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => bills.markPaid(bill.billId),
                    child: const Text('Mark paid'),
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
