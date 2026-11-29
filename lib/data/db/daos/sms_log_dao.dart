import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/other_tables.dart';

part 'sms_log_dao.g.dart';

/// Every bank SMS seen and what happened to it.
@DriftAccessor(tables: [SmsLog])
class SmsLogDao extends DatabaseAccessor<KoinDatabase> with _$SmsLogDaoMixin {
  SmsLogDao(super.attachedDatabase);

  /// Insert or replace (re-processing an SMS updates its status).
  Future<void> putAll(List<SmsLogCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(smsLog, rows));

  /// Which of [keys] were already processed, so a re-scan can skip them. Failed ones are retried.
  ///
  /// With [onlyStatuses], only keys stored with one of those statuses count as known.
  Future<Set<String>> knownKeys(
    Iterable<String> keys, {
    Set<String>? onlyStatuses,
  }) async {
    final list = keys.toList();
    final out = <String>{};
    for (var i = 0; i < list.length; i += 500) {
      final chunk = list.sublist(
        i,
        i + 500 > list.length ? list.length : i + 500,
      );
      final q = selectOnly(smsLog)
        ..addColumns([smsLog.smsKey])
        ..where(
          smsLog.smsKey.isIn(chunk) &
              (onlyStatuses == null
                  ? smsLog.status.isNotValue('error')
                  : smsLog.status.isIn(onlyStatuses)),
        );
      out.addAll((await q.get()).map((r) => r.read(smsLog.smsKey)!));
    }
    return out;
  }

  /// Newest processed SMS time, for incremental inbox scans. Null when nothing is stored yet.
  Future<int?> latestTimestampMs() async {
    final m = smsLog.timestampMs.max();
    final q = selectOnly(smsLog)..addColumns([m]);
    return (await q.getSingle()).read(m);
  }

  /// status -> count
  Stream<Map<String, int>> watchStatusCounts() {
    final n = smsLog.smsKey.count();
    final q = selectOnly(smsLog)
      ..addColumns([smsLog.status, n])
      ..groupBy([smsLog.status]);
    return q.watch().map(
      (rows) => {for (final r in rows) r.read(smsLog.status)!: r.read(n) ?? 0},
    );
  }

  /// SMS with the given status, newest first (e.g. rejected ones for "report a missed SMS").
  Stream<List<SmsLogRow>> watchByStatus(String status, {int limit = 200}) =>
      (select(smsLog)
            ..where((s) => s.status.equals(status))
            ..orderBy([(s) => OrderingTerm.desc(s.timestampMs)])
            ..limit(limit))
          .watch();

  /// Rows of one origin with `fromMs <= timestampMs <= toMs` (for pairing live SMS with their inbox copy).
  Future<List<SmsLogRow>> rowsInRange(String origin, int fromMs, int toMs) =>
      (select(smsLog)..where(
            (s) =>
                s.origin.equals(origin) &
                s.timestampMs.isBetweenValues(fromMs, toMs),
          ))
          .get();

  /// Live SMS keys that already have their inbox copy recorded.
  Future<Set<String>> claimedEchoes() async {
    final rows = await (select(
      smsLog,
    )..where((s) => s.status.equals('echo'))).get();
    return {
      for (final r in rows)
        if (r.reason != null && r.reason!.startsWith('echo:'))
          r.reason!.substring(5),
    };
  }

  Future<int> setStatus(
    String smsKey,
    String status, {
    String? reason,
    String? txnId,
  }) => (update(smsLog)..where((s) => s.smsKey.equals(smsKey))).write(
    SmsLogCompanion(
      status: Value(status),
      reason: Value(reason),
      txnId: Value(txnId),
    ),
  );
}
