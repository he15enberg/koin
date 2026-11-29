import 'package:get/get.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/models/ist_month.dart';
import 'package:koin/data/models/read_models.dart';
import 'package:koin/data/repositories/account_repository.dart';
import 'package:koin/data/repositories/bill_repository.dart';
import 'package:koin/data/repositories/transaction_repository.dart';

/// Home screen data: this month's transactions and totals, accounts and upcoming bills. All live.
class TransactionController extends GetxController {
  static TransactionController get instance => Get.find();

  final _txns = Get.find<TransactionRepository>();
  final _accounts = Get.find<AccountRepository>();
  final _bills = Get.find<BillRepository>();

  final month = IstMonth.of(DateTime.now());
  late final IstMonth lastMonth = month.previous;

  final RxList<TransactionView> monthTransactions = <TransactionView>[].obs;
  final Rx<PeriodTotals> monthTotals = PeriodTotals.zero.obs;
  final Rx<PeriodTotals> lastMonthTotals = PeriodTotals.zero.obs;
  final RxList<AccountRow> accounts = <AccountRow>[].obs;
  final RxList<BillRow> upcomingBills = <BillRow>[].obs;

  /// Spend and income per month, newest first (Trends tab).
  final RxList<MonthTotal> months = <MonthTotal>[].obs;
  final RxBool isLoading = true.obs;

  int get monthSpendMinor => monthTotals.value.debitMinor;

  @override
  void onInit() {
    super.onInit();
    monthTransactions.bindStream(
      _txns.watchMonth(month).map((list) {
        isLoading.value = false;
        return list;
      }),
    );
    monthTotals.bindStream(_txns.watchTotals(month));
    lastMonthTotals.bindStream(_txns.watchTotals(lastMonth));
    accounts.bindStream(_accounts.watchAll());
    upcomingBills.bindStream(_bills.watchUpcoming(DateTime.now()));
    months.bindStream(_txns.watchMonthlyTotals());
  }
}
