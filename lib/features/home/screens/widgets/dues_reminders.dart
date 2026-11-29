import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/widgets/button/section_expand_button.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

class KDuesAndReminders extends StatelessWidget {
  const KDuesAndReminders({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dues & Reminders',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: HelperFunctions.getThemeModeColor(),
                  ),
                ),
                const Icon(Icons.add),
              ],
            ),
          ),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, index) {
                return Container(
                  width: 250, // Fixed width for each item
                  margin: EdgeInsets.only(left: 15, right: index == 4 ? 15 : 0),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7.5,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(9),
                          ),
                          color: HelperFunctions.getPrimaryWithOpacity(
                            opacity: 0.2,
                          ),
                        ),
                        child: Row(
                          spacing: 5,
                          children: [
                            const KSimpleCircularIconButton(
                              iconsize: 17.5,
                              icon: Iconsax.refresh_circle,
                              backgroundColor: AppColors.primary,
                              iconColor: Colors.white,
                            ),
                            Text(
                              'Repeats Monthly',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              '31 Aug 25',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            spacing: 5,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'John Doe',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      Formatters.formatToRupees(25000),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Set reminder?',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelMedium,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min, // Key fix
                                    children: [
                                      Text(
                                        'Yes',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .copyWith(color: AppColors.primary),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'No',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .copyWith(color: AppColors.primary),
                                      ),
                                    ],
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
              },
            ),
          ),
          const SizedBox(height: 7.5),

          const KSectionExpandButton(),
          const SizedBox(height: 7.5),
        ],
      ),
    );
  }
}
