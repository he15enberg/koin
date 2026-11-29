import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:koin/common/widgets/appbar/screen_appbar.dart';
import 'package:koin/common/widgets/bank_logo.dart';
import 'package:koin/core/bank_brands.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/repositories/account_repository.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

/// Every account / card detected from SMS.
class BankListScreen extends StatelessWidget {
  const BankListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    final repo = Get.find<AccountRepository>();

    return Scaffold(
      appBar: const KScreenAppBar(text: 'Accounts'),
      body: StreamBuilder<List<AccountRow>>(
        stream: repo.watchAll(includeHidden: true),
        builder: (context, snap) {
          final accounts = snap.data ?? const <AccountRow>[];
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text(
                  "We've detected these accounts from your SMS.",
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              const SizedBox(height: 10),
              for (final a in accounts)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 7.5,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? AppColors.darkerGrey : AppColors.grey,
                      ),
                    ),
                  ),
                  child: Row(
                    spacing: 7.5,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color:
                              BankBrands.of(a.bank)?.lightColor ??
                              AppColors.softGrey,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: KBankLogo(bank: a.bank, size: 50),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.displayName ?? a.bank,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              '${a.kind == 'card' ? 'Card' : 'A/c'} xx${a.accountLast4}',
                              style: Theme.of(context).textTheme.bodyMedium!
                                  .copyWith(color: AppColors.darkGrey),
                            ),
                          ],
                        ),
                      ),
                      if (a.latestBalanceMinor != null)
                        Text(Formatters.money(a.latestBalanceMinor!)),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
