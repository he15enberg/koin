import 'package:drift/drift.dart';

import '../../models/read_models.dart';
import '../app_database.dart';
import '../tables/other_tables.dart';

part 'bills_dao.g.dart';

/// Bill / due reminders.
@DriftAccessor(tables: [Bills])
class BillsDao extends DatabaseAccessor<KoinDatabase> with _$BillsDaoMixin {
  BillsDao(super.attachedDatabase);

  /// New bills are inserted; a repeated reminder refreshes amounts and dates but keeps the user's status.
  Future<void> upsertAll(List<BillsCompanion> rows) => batch((b) {
    for (final c in rows) {
      b.insert(
        bills,
        c,
        onConflict: DoUpdate(
          (_) => c.copyWith(
            status: const Value.absent(),
            createdAt: const Value.absent(),
          ),
        ),
      );
    }
  });

  /// Bills still due on or after [fromDate] (yyyy-MM-dd), soonest first. Bills without a date come last.
  Stream<List<BillRow>> watchUpcoming(String fromDate) =>
      (select(bills)
            ..where(
              (b) =>
                  b.status.equals(BillStatus.due) &
                  (b.dueDate.isNull() |
                      b.dueDate.isBiggerOrEqualValue(fromDate)),
            )
            ..orderBy([
              (b) =>
                  OrderingTerm(expression: b.dueDate, nulls: NullsOrder.last),
            ]))
          .watch();

  Future<int> setStatus(String billId, String status) =>
      (update(bills)..where((b) => b.billId.equals(billId))).write(
        BillsCompanion(status: Value(status)),
      );
}
