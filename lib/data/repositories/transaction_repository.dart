import 'dart:convert';

import '../db/app_database.dart';
import '../models/ist_month.dart';
import '../models/read_models.dart';

/// What controllers use for transactions: reactive reads and user edits. Ingestion lives in step 5's service.
class TransactionRepository {
  TransactionRepository(this._db);

  final KoinDatabase _db;

  Stream<List<TransactionView>> watchMonth(IstMonth m) =>
      _db.transactionsDao.watchRange(m.startMs, m.endMs);

  Stream<List<TransactionView>> watchRecent([int limit = 20]) =>
      _db.transactionsDao.watchRecent(limit);

  Stream<TransactionView?> watchById(String id) =>
      _db.transactionsDao.watchById(id);

  Stream<PeriodTotals> watchTotals(IstMonth m) =>
      _db.transactionsDao.watchTotals(m.startMs, m.endMs);

  Stream<List<CategoryTotal>> watchCategoryTotals(IstMonth m) =>
      _db.transactionsDao.watchCategoryTotals(m.startMs, m.endMs);

  Stream<List<MonthTotal>> watchMonthlyTotals() =>
      _db.transactionsDao.watchMonthlyTotals();

  Stream<List<PayeeTotal>> watchPayeeTotals(IstMonth m) =>
      _db.transactionsDao.watchPayeeTotals(m.startMs, m.endMs);

  Future<int> visitCount(String id) => _db.transactionsDao.visitCount(id);

  /// Sets this transaction's category. With [remember], every past and future transaction with the same payee
  /// shows [category] too (unless the user picked something else for it).
  Future<void> setCategory(
    String id,
    String category, {
    bool remember = false,
  }) => _db.transaction(() async {
    await _db.transactionsDao.setCategoryUser(id, category);
    if (!remember) return;
    final row = (await _db.transactionsDao.watchById(id).first)?.row;
    final key = row?.payeeKey;
    if (key != null) await _db.merchantRulesDao.put(key, category);
  });

  /// Back to the automatic category (rule or engine).
  Future<void> clearCategory(String id) =>
      _db.transactionsDao.setCategoryUser(id, null);

  Future<void> setNotes(String id, String? notes) =>
      _db.transactionsDao.setNotes(
        id,
        (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      );

  Future<void> setTags(String id, List<String> tags) =>
      _db.transactionsDao.setTagsJson(
        id,
        jsonEncode(
          tags.map((t) => t.trim()).where((t) => t.isNotEmpty).toSet().toList(),
        ),
      );

  static List<String> tagsOf(TransactionView v) =>
      (jsonDecode(v.row.tags) as List).cast<String>();

  /// Excluded transactions stay in the list but don't count towards totals.
  Future<void> setExcluded(String id, {required bool excluded}) =>
      _db.transactionsDao.setExcluded(id, excluded: excluded);

  Future<void> setLocation(String id, double? lat, double? lng) =>
      _db.transactionsDao.setLocation(id, lat, lng);
}
