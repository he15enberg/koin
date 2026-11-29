import 'package:drift/drift.dart';

import '../../models/ist_month.dart';
import '../../models/read_models.dart';
import '../app_database.dart';
import '../tables/other_tables.dart';
import '../tables/transactions_table.dart';

part 'transactions_dao.g.dart';

/// Transaction queries. Lists come back as [TransactionView]s with the shown category resolved in SQL.
@DriftAccessor(tables: [Transactions, MerchantRules])
class TransactionsDao extends DatabaseAccessor<KoinDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.attachedDatabase);

  /// user pick ?? merchant rule ?? engine ?? 'Other'
  late final Expression<String> _shown = coalesce([
    transactions.categoryUser,
    merchantRules.category,
    transactions.category,
    const Constant('Other'),
  ]);

  /// Counted in spend/income totals: not excluded by the user, not a transfer between own accounts.
  Expression<bool> get _counted =>
      transactions.excluded.equals(false) &
      transactions.type.isNotValue('TRANSFER');

  Expression<bool> _inRange(int fromMs, int toMs) =>
      transactions.txnAt.isBiggerOrEqualValue(fromMs) &
      transactions.txnAt.isSmallerThanValue(toMs);

  Join<HasResultSet, dynamic> get _ruleJoin => leftOuterJoin(
    merchantRules,
    merchantRules.payeeKey.equalsExp(transactions.payeeKey),
  );

  // ---------------------------------------------------------------- writes

  /// Inserts new transactions, or refreshes the engine-owned columns of existing ones.
  /// User-owned columns (categoryUser, notes, tags, excluded, lat/lng) and createdAt are never overwritten.
  Future<void> upsertAll(List<TransactionsCompanion> rows) => batch((b) {
    for (final c in rows) {
      b.insert(
        transactions,
        c,
        onConflict: DoUpdate(
          (_) => c.copyWith(createdAt: const Value.absent()),
        ),
      );
    }
  });

  Future<int> _patch(String id, TransactionsCompanion c) =>
      (update(transactions)..where((t) => t.txnId.equals(id))).write(
        c.copyWith(updatedAt: Value(DateTime.now().millisecondsSinceEpoch)),
      );

  Future<int> setCategoryUser(String id, String? category) =>
      _patch(id, TransactionsCompanion(categoryUser: Value(category)));

  Future<int> setNotes(String id, String? notes) =>
      _patch(id, TransactionsCompanion(notes: Value(notes)));

  Future<int> setTagsJson(String id, String tagsJson) =>
      _patch(id, TransactionsCompanion(tags: Value(tagsJson)));

  Future<int> setExcluded(String id, {required bool excluded}) =>
      _patch(id, TransactionsCompanion(excluded: Value(excluded)));

  Future<int> setLocation(String id, double? lat, double? lng) =>
      _patch(id, TransactionsCompanion(lat: Value(lat), lng: Value(lng)));

  // ---------------------------------------------------------------- reads

  TransactionView _view(TypedResult r) {
    final row = r.readTable(transactions);
    final rule = r.readTableOrNull(merchantRules);
    final source = row.categoryUser != null
        ? CategorySource.user
        : rule != null
        ? CategorySource.rule
        : row.category != null
        ? CategorySource.engine
        : CategorySource.fallback;
    return TransactionView(row: row, category: r.read(_shown)!, source: source);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _list() =>
      select(transactions).join([_ruleJoin])
        ..addColumns([_shown])
        ..orderBy([
          OrderingTerm.desc(transactions.txnAt),
          OrderingTerm.desc(transactions.txnId),
        ]);

  /// Newest first, `fromMs <= txnAt < toMs`.
  Stream<List<TransactionView>> watchRange(int fromMs, int toMs) =>
      (_list()..where(_inRange(fromMs, toMs))).watch().map(
        (rs) => rs.map(_view).toList(),
      );

  Stream<List<TransactionView>> watchRecent(int limit) =>
      (_list()..limit(limit)).watch().map((rs) => rs.map(_view).toList());

  Stream<TransactionView?> watchById(String id) =>
      (_list()..where(transactions.txnId.equals(id))).watchSingleOrNull().map(
        (r) => r == null ? null : _view(r),
      );

  /// Raw rows with `txnAt >= sinceMs`, for reconcile() against the next import batch.
  Future<List<TxnRow>> rowsSince(int sinceMs) => (select(
    transactions,
  )..where((t) => t.txnAt.isBiggerOrEqualValue(sinceMs))).get();

  /// Which of [ids] are already stored.
  Future<Set<String>> existingIds(Iterable<String> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return {};
    final out = <String>{};
    for (var i = 0; i < list.length; i += 500) {
      final chunk = list.sublist(
        i,
        i + 500 > list.length ? list.length : i + 500,
      );
      final q = selectOnly(transactions)
        ..addColumns([transactions.txnId])
        ..where(transactions.txnId.isIn(chunk));
      out.addAll((await q.get()).map((r) => r.read(transactions.txnId)!));
    }
    return out;
  }

  Future<int> count() async {
    final c = transactions.txnId.count();
    final q = selectOnly(transactions)..addColumns([c]);
    return (await q.getSingle()).read(c) ?? 0;
  }

  // ---------------------------------------------------------------- totals (SQL, not loops)

  Stream<PeriodTotals> watchTotals(int fromMs, int toMs) {
    final sum = transactions.amountMinor.sum();
    final q = selectOnly(transactions)
      ..addColumns([transactions.direction, sum])
      ..where(_counted & _inRange(fromMs, toMs))
      ..groupBy([transactions.direction]);
    return q.watch().map((rows) {
      var debit = 0, credit = 0;
      for (final r in rows) {
        final v = r.read(sum) ?? 0;
        if (r.read(transactions.direction) == 'debit') {
          debit = v;
        } else {
          credit = v;
        }
      }
      return PeriodTotals(debitMinor: debit, creditMinor: credit);
    });
  }

  /// Per shown category, largest first.
  Stream<List<CategoryTotal>> watchCategoryTotals(int fromMs, int toMs) {
    final sum = transactions.amountMinor.sum();
    final n = transactions.txnId.count();
    final q = selectOnly(transactions).join([_ruleJoin])
      ..addColumns([_shown, transactions.direction, sum, n])
      ..where(_counted & _inRange(fromMs, toMs))
      ..groupBy([_shown, transactions.direction])
      ..orderBy([OrderingTerm.desc(sum)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          CategoryTotal(
            category: r.read(_shown)!,
            isDebit: r.read(transactions.direction) == 'debit',
            totalMinor: r.read(sum) ?? 0,
            count: r.read(n) ?? 0,
          ),
      ],
    );
  }

  /// Removes a stored transaction that turned out to be a duplicate of [keepId], moving the user's edits
  /// (category, notes, tags, excluded, location) to [keepId] when it has none of its own.
  Future<void> mergeInto(String dropId, String keepId) => transaction(() async {
    if (dropId == keepId) return; // never delete a row into itself
    final drop = await (select(
      transactions,
    )..where((t) => t.txnId.equals(dropId))).getSingleOrNull();
    final keep = await (select(
      transactions,
    )..where((t) => t.txnId.equals(keepId))).getSingleOrNull();
    if (drop == null) return;
    if (keep != null) {
      await _patch(
        keepId,
        TransactionsCompanion(
          categoryUser: Value(keep.categoryUser ?? drop.categoryUser),
          notes: Value(keep.notes ?? drop.notes),
          tags: Value(keep.tags == '[]' ? drop.tags : keep.tags),
          excluded: Value(keep.excluded || drop.excluded),
          lat: Value(keep.lat ?? drop.lat),
          lng: Value(keep.lng ?? drop.lng),
        ),
      );
    }
    await (delete(transactions)..where((t) => t.txnId.equals(dropId))).go();
  });

  /// Spend and income per IST month (newest first), for the month bar chart.
  Stream<List<MonthTotal>> watchMonthlyTotals() =>
      customSelect(
        "SELECT strftime('%Y-%m', txn_at / 1000 + 19800, 'unixepoch') AS ym, "
        "SUM(CASE WHEN direction = 'debit' THEN amount_minor ELSE 0 END) AS debit, "
        "SUM(CASE WHEN direction = 'credit' THEN amount_minor ELSE 0 END) AS credit "
        "FROM transactions WHERE excluded = 0 AND type <> 'TRANSFER' "
        'GROUP BY ym ORDER BY ym DESC',
        readsFrom: {transactions},
      ).watch().map(
        (rows) => [
          for (final r in rows)
            MonthTotal(
              month: IstMonth(
                int.parse(r.read<String>('ym').substring(0, 4)),
                int.parse(r.read<String>('ym').substring(5, 7)),
              ),
              debitMinor: r.read<int?>('debit') ?? 0,
              creditMinor: r.read<int?>('credit') ?? 0,
            ),
        ],
      );

  /// Spend per payee over a period, most visits first.
  Stream<List<PayeeTotal>> watchPayeeTotals(int fromMs, int toMs) {
    final name = coalesce([
      transactions.payee,
      transactions.vpa,
      const Constant('Unknown'),
    ]);
    final sum = transactions.amountMinor.sum();
    final n = transactions.txnId.count();
    final q = selectOnly(transactions)
      ..addColumns([name, sum, n])
      ..where(
        _counted &
            _inRange(fromMs, toMs) &
            transactions.direction.equals('debit'),
      )
      ..groupBy([name])
      ..orderBy([OrderingTerm.desc(n), OrderingTerm.desc(sum)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          PayeeTotal(
            name: r.read(name)!,
            totalMinor: r.read(sum) ?? 0,
            count: r.read(n) ?? 0,
          ),
      ],
    );
  }

  /// How many counted debits went to the payee of [txnId] (all time).
  Future<int> visitCount(String txnId) async {
    final row = await (select(
      transactions,
    )..where((t) => t.txnId.equals(txnId))).getSingleOrNull();
    if (row?.payeeKey == null) return 0;
    final n = transactions.txnId.count();
    final q = selectOnly(transactions)
      ..addColumns([n])
      ..where(transactions.payeeKey.equals(row!.payeeKey!) & _counted);
    return (await q.getSingle()).read(n) ?? 0;
  }
}
