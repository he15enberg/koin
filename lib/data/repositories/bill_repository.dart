import '../db/app_database.dart';
import '../models/read_models.dart';

/// Upcoming bills / dues read from SMS.
class BillRepository {
  BillRepository(this._db);

  final KoinDatabase _db;

  /// Due bills from [today] on (IST date), soonest first.
  Stream<List<BillRow>> watchUpcoming(DateTime today) {
    final d = today.toUtc().add(const Duration(hours: 5, minutes: 30));
    String two(int v) => v.toString().padLeft(2, '0');
    return _db.billsDao.watchUpcoming(
      '${d.year}-${two(d.month)}-${two(d.day)}',
    );
  }

  Future<void> markPaid(String billId) =>
      _db.billsDao.setStatus(billId, BillStatus.paid);

  Future<void> dismiss(String billId) =>
      _db.billsDao.setStatus(billId, BillStatus.dismissed);
}
