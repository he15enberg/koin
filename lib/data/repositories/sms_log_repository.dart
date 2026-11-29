import '../db/app_database.dart';
import '../models/read_models.dart';

/// Processed-SMS bookkeeping: skip known SMS on re-scan, show import stats, list rejected SMS.
class SmsLogRepository {
  SmsLogRepository(this._db);

  final KoinDatabase _db;

  Future<Set<String>> knownKeys(Iterable<String> keys) =>
      _db.smsLogDao.knownKeys(keys);

  Future<int?> latestTimestampMs() => _db.smsLogDao.latestTimestampMs();

  Stream<Map<String, int>> watchStatusCounts() =>
      _db.smsLogDao.watchStatusCounts();

  Stream<List<SmsLogRow>> watchRejected({int limit = 200}) =>
      _db.smsLogDao.watchByStatus(SmsStatus.rejected, limit: limit);
}
