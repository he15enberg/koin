import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/widgets/appbar/screen_appbar.dart';
import 'package:koin/common/widgets/bank_logo.dart';
import 'package:koin/common/widgets/button/simple_circular_icon_button.dart';
import 'package:koin/common/widgets/transaction/section.dart';
import 'package:koin/common/widgets/transaction/transaction_box.dart';
import 'package:koin/core/categories.dart';
import 'package:koin/features/transactions/controllers/transaction_detail_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/formatters/formatters.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key, required this.id});

  /// The transaction's `txnId`.
  final String id;

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    return GetX<TransactionDetailController>(
      init: TransactionDetailController(id),
      global: false,
      builder: (c) {
        final v = c.view.value;
        if (v == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final row = v.row;
        final textTheme = Theme.of(context).textTheme;
        return Scaffold(
          appBar: KScreenAppBar(
            text: v.isDebit ? 'Debit Transaction' : 'Credit Transaction',
            action: const KSimpleCircularIconButton(
              icon: Iconsax.menu,
              iconsize: 17.5,
              padding: 7,
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Column(
                children: [
                  KTransactionBox(
                    date: Formatters.formatDateTimeToLongString(v.at),
                    merchantName: v.displayName,
                    visitsText:
                        '${c.visits.value} visit${c.visits.value == 1 ? '' : 's'}',
                    isDebit: v.isDebit,
                    amount: Formatters.money(v.amountMinor, exact: true),
                    category: AppCategories.of(v.category, isDebit: v.isDebit),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withAlpha((255 * 0.5).toInt()),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        KBankLogo(bank: row.bank, size: 30),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            row.bank,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium!.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (row.accountLast4 != null) ...[
                          const SizedBox(width: 5),
                          Text(
                            '•${row.accountLast4}',
                            style: textTheme.bodyLarge,
                          ),
                        ],
                        const Spacer(),
                        Text('Expense', style: textTheme.bodySmall),
                        Transform.scale(
                          scale: 0.75,
                          child: Switch(
                            value: !row.excluded,
                            onChanged: (on) => c.setCounted(counted: on),
                          ),
                        ),
                      ],
                    ),
                  ),

                  KTransactionSection(
                    icon: Iconsax.note_1,
                    title: 'Notes',
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7.5),
                      child: Focus(
                        onFocusChange: (has) {
                          if (!has) c.saveNotes();
                        },
                        child: TextField(
                          controller: c.notesController,
                          maxLines: null,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => c.saveNotes(),
                        ),
                      ),
                    ),
                  ),
                  const KTransactionSection(
                    icon: Iconsax.tag,
                    title: 'Tags',
                    action: Icon(Iconsax.add),
                  ),
                  KTransactionSection(
                    icon: Iconsax.firstline,
                    title: 'Other Info',
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7.5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (row.vpa != null) ...[
                            Text('UPI ID', style: textTheme.labelMedium),
                            Text(row.vpa!),
                            const Divider(),
                          ],
                          Text('Ref No', style: textTheme.labelMedium),
                          Text(row.reference ?? 'Unknown'),
                          const Divider(),
                          Text('SMS', style: textTheme.labelMedium),
                          Text('[${row.sender}]\n${row.smsBody}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
