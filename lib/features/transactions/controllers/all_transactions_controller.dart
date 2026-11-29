import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:koin/data/models/ist_month.dart';
import 'package:koin/data/models/read_models.dart';
import 'package:koin/data/repositories/transaction_repository.dart';
import 'package:koin/features/transactions/screens/all_transactions/sections/categories_section.dart';
import 'package:koin/features/transactions/screens/all_transactions/sections/merchants_section.dart';
import 'package:koin/features/transactions/screens/all_transactions/sections/transactions_section.dart';

/// All-transactions screen: one IST month at a time, with categories, merchants and a month bar chart.
class AllTransactionsController extends GetxController
    with GetSingleTickerProviderStateMixin {
  static AllTransactionsController get instance => Get.find();

  final _repo = Get.find<TransactionRepository>();

  final tabs = const [
    (name: 'Transactions', section: KTransactionsSection()),
    (name: 'Categories', section: KCategoriesSection()),
    (name: 'Merchants', section: KMerchantSection()),
  ];

  final RxBool isGraphOpen = false.obs;
  final Rx<IstMonth> selectedMonth = IstMonth.of(DateTime.now()).obs;
  final RxList<TransactionView> monthTransactions = <TransactionView>[].obs;
  final RxList<CategoryTotal> categoryTotals = <CategoryTotal>[].obs;
  final RxList<PayeeTotal> payeeTotals = <PayeeTotal>[].obs;
  final Rx<PeriodTotals> monthTotals = PeriodTotals.zero.obs;

  /// Newest month first.
  final RxList<MonthTotal> months = <MonthTotal>[].obs;
  final RxBool isLoading = true.obs;

  late AnimationController animationController;
  late Animation<double> sizeAnimation;
  final _subs = <StreamSubscription<Object?>>[];

  /// Spend categories only (the credit side is income, not spending).
  List<CategoryTotal> get spendCategories =>
      categoryTotals.where((c) => c.isDebit).toList();

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    sizeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.fastOutSlowIn,
    );
    months.bindStream(_repo.watchMonthlyTotals());
    _watch(selectedMonth.value);
    ever(selectedMonth, _watch);
  }

  void _watch(IstMonth m) {
    for (final s in _subs) {
      s.cancel();
    }
    _subs
      ..clear()
      ..add(
        _repo.watchMonth(m).listen((list) {
          monthTransactions.assignAll(list);
          isLoading.value = false;
        }),
      )
      ..add(_repo.watchCategoryTotals(m).listen(categoryTotals.assignAll))
      ..add(_repo.watchPayeeTotals(m).listen(payeeTotals.assignAll))
      ..add(_repo.watchTotals(m).listen((t) => monthTotals.value = t));
  }

  void changeMonth(IstMonth m) => selectedMonth.value = m;

  void toggleGraph() {
    isGraphOpen.value = !isGraphOpen.value;
    if (isGraphOpen.value) {
      animationController.forward();
    } else {
      animationController.reverse();
    }
  }

  @override
  void onClose() {
    for (final s in _subs) {
      s.cancel();
    }
    animationController.dispose();
    super.onClose();
  }
}
