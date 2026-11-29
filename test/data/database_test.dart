import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/mappers/engine_mapper.dart';
import 'package:koin/data/models/ist_month.dart';
import 'package:koin/data/models/read_models.dart';
import 'package:koin/data/repositories/bill_repository.dart';
import 'package:koin/data/repositories/settings_repository.dart';
import 'package:koin/data/repositories/transaction_repository.dart';
import 'package:koin_engine/koin_engine.dart';

/// Builds an engine transaction with sensible defaults for tests (all fake data).
KoinTransaction txn(
  String id, {
  int minor = 10000,
  TxnDirection direction = TxnDirection.debit,
  TxnType type = TxnType.expense,
  String? payee = 'Swiggy',
  String? category = 'Food & Drinks',
  String txnDate = '2026-11-10T12:00:00',
  String? last4 = '1234',
}) => KoinTransaction(
  txnId: id,
  direction: direction,
  type: type,
  amount: Money(minor),
  bank: 'HDFC Bank',
  sender: 'VM-HDFCBK-S',
  smsBody: 'test sms $id',
  smsTimestampMs: 0,
  txnDate: txnDate,
  accountLast4: last4,
  payee: payee,
  category: category,
);

void main() {
  late KoinDatabase db;
  late TransactionRepository repo;
  const nov = IstMonth(2026, 11);

  Future<void> save(List<KoinTransaction> ts, {int now = 1}) => db
      .transactionsDao
      .upsertAll([for (final t in ts) EngineMapper.toCompanion(t, nowMs: now)]);

  setUp(() {
    db = KoinDatabase(NativeDatabase.memory());
    repo = TransactionRepository(db);
  });
  tearDown(() => db.close());

  group('IstMonth / txnAt', () {
    test('month boundaries are IST midnights', () {
      // 2026-11-01 00:00 IST == 2026-10-31 18:30 UTC
      expect(
        nov.startMs,
        DateTime.utc(2026, 10, 31, 18, 30).millisecondsSinceEpoch,
      );
      expect(
        nov.endMs,
        DateTime.utc(2026, 11, 30, 18, 30).millisecondsSinceEpoch,
      );
      expect(const IstMonth(2026, 12).next, const IstMonth(2027, 1));
      expect(
        IstMonth.of(DateTime.utc(2026, 10, 31, 19)),
        nov,
      ); // already November in India
    });

    test(
      'date-time is read as IST; date-only uses SMS time when on the same day',
      () {
        final noonIst = DateTime.utc(
          2026,
          11,
          10,
          6,
          30,
        ).millisecondsSinceEpoch;
        expect(EngineMapper.txnAtMs('2026-11-10T12:00:00', 0), noonIst);
        expect(EngineMapper.txnAtMs('2026-11-10', noonIst), noonIst);
        final midnight = DateTime.utc(
          2026,
          11,
          9,
          18,
          30,
        ).millisecondsSinceEpoch;
        expect(
          EngineMapper.txnAtMs(
            '2026-11-10',
            noonIst + Duration.millisecondsPerDay,
          ),
          midnight,
        );
        expect(EngineMapper.txnAtMs(null, 42), 42);
      },
    );
  });

  group('transactions', () {
    test('upsert is idempotent and never overwrites user edits', () async {
      await save([txn('a')]);
      await repo.setNotes('a', ' lunch ');
      await repo.setCategory('a', 'Shopping');
      await repo.setExcluded('a', excluded: true);

      // re-import with changed engine data
      await save([txn('a', minor: 12345, category: 'Groceries')], now: 99);
      await save([txn('a', minor: 12345, category: 'Groceries')], now: 100);

      expect(await db.transactionsDao.count(), 1);
      final v = (await repo.watchById('a').first)!;
      expect(v.amountMinor, 12345); // engine column refreshed
      expect(v.row.category, 'Groceries');
      expect(v.row.notes, 'lunch'); // user columns kept
      expect(v.row.categoryUser, 'Shopping');
      expect(v.row.excluded, isTrue);
      expect(v.row.createdAt, 1); // first insert time kept
      expect(v.category, 'Shopping');
      expect(v.source, CategorySource.user);
    });

    test('shown category: user > remembered rule > engine > Other', () async {
      await save([
        txn('a', payee: 'Ramesh Kumar', category: 'Transfer'),
        txn('b', payee: 'RAMESH  kumar', category: 'Transfer'),
        txn('c', payee: 'Ramesh Kumar', category: 'Transfer'),
        txn('d', payee: 'Unknown Shop', category: null),
      ]);
      await repo.setCategory('c', 'Bills'); // explicit pick, not remembered
      await repo.setCategory('a', 'Groceries', remember: true);

      final byId = {for (final v in await repo.watchMonth(nov).first) v.id: v};
      expect(byId['a']!.category, 'Groceries');
      expect(byId['b']!.category, 'Groceries'); // same payee key -> rule
      expect(byId['b']!.source, CategorySource.rule);
      expect(byId['c']!.category, 'Bills'); // user pick beats rule
      expect(byId['d']!.category, 'Other');
      expect(byId['d']!.source, CategorySource.fallback);
      expect(await db.merchantRulesDao.asMap(), {'ramesh kumar': 'Groceries'});

      await repo.clearCategory('a');
      expect(
        (await repo.watchById('a').first)!.category,
        'Groceries',
      ); // still the rule
    });

    test('lists are newest first and limited to the IST month', () async {
      await save([
        txn('old', txnDate: '2026-10-31T23:59:00'),
        txn('x', txnDate: '2026-11-01T00:00:00'),
        txn('y', txnDate: '2026-11-20T09:00:00'),
        txn('next', txnDate: '2026-12-01T00:00:00'),
      ]);
      expect((await repo.watchMonth(nov).first).map((v) => v.id), ['y', 'x']);
      expect((await repo.watchRecent(2).first).map((v) => v.id), ['next', 'y']);
    });

    test(
      'totals and category totals come from SQL and skip transfers and excluded rows',
      () async {
        await save([
          txn('food1', minor: 20000),
          txn('food2', minor: 5050),
          txn('fuel', minor: 30000, payee: 'HPCL', category: 'Fuel'),
          txn(
            'self',
            minor: 99900,
            type: TxnType.transfer,
            category: 'Transfer',
          ),
          txn('skip', minor: 77700, payee: 'Zudio', category: 'Shopping'),
          txn(
            'salary',
            minor: 5000000,
            direction: TxnDirection.credit,
            type: TxnType.income,
            payee: 'ACME',
            category: 'Salary',
          ),
          txn('dec', minor: 1, txnDate: '2026-12-02T10:00:00'),
        ]);
        await repo.setExcluded('skip', excluded: true);

        expect(
          await repo.watchTotals(nov).first,
          const PeriodTotals(debitMinor: 55050, creditMinor: 5000000),
        );
        final cats = await repo.watchCategoryTotals(nov).first;
        expect(
          [
            for (final c in cats)
              '${c.category}:${c.isDebit}:${c.totalMinor}:${c.count}',
          ],
          [
            'Salary:false:5000000:1',
            'Fuel:true:30000:1',
            'Food & Drinks:true:25050:2',
          ],
        );
      },
    );

    test('streams update on writes', () async {
      final seen = <int>[];
      final sub = repo.watchTotals(nov).listen((t) => seen.add(t.debitMinor));
      await pumpEventQueue();
      await save([txn('a', minor: 100)]);
      await pumpEventQueue();
      await save([txn('b', minor: 200)]);
      await pumpEventQueue();
      await sub.cancel();
      expect(seen, [0, 100, 300]);
    });

    test('tags are stored as a clean JSON list', () async {
      await save([txn('a')]);
      await repo.setTags('a', [' trip ', 'goa', 'trip', '']);
      expect(TransactionRepository.tagsOf((await repo.watchById('a').first)!), [
        'trip',
        'goa',
      ]);
    });
  });

  group('engine mapper', () {
    test('a parsed SMS round-trips through the database unchanged', () async {
      final engine = KoinEngine();
      final r = engine.parse(
        const Sms(
          body:
              'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 12/10/26 Ref 6123456 Not You? Call bank',
          sender: 'VM-HDFCBK-S',
          timestampMs: 1760000000000,
        ),
      );
      expect(r.isTransaction, isTrue);
      final t = r.transaction!.copyWith(category: 'Food & Drinks');
      await save([t]);
      final back = EngineMapper.fromRow(
        (await db.transactionsDao.rowsSince(0)).single,
      );
      expect(back.toJson()..remove('sms_id'), t.toJson()..remove('sms_id'));
      expect(EngineMapper.statusOf(r), SmsStatus.txn);
    });
  });

  group('other tables', () {
    test(
      'bill reminders: repeat refreshes amount but keeps the user status',
      () async {
        final bills = BillRepository(db);
        BillsCompanion bill(int due) => BillsCompanion(
          billId: const Value('b1'),
          kind: const Value('credit_card'),
          biller: const Value('HDFC Card'),
          amountDueMinor: Value(due),
          dueDate: const Value('2026-12-05'),
          createdAt: const Value(1),
        );
        await db.billsDao.upsertAll([bill(100)]);
        final today = DateTime.utc(2026, 11, 29);
        expect(
          (await bills.watchUpcoming(today).first).single.amountDueMinor,
          100,
        );
        await bills.markPaid('b1');
        await db.billsDao.upsertAll([bill(200)]);
        final row = await (db.select(db.bills)).getSingle();
        expect([row.amountDueMinor, row.status], [200, BillStatus.paid]);
        expect(await bills.watchUpcoming(today).first, isEmpty);
      },
    );

    test('balance snapshots move the latest balance forward only', () async {
      BalanceSnapshotsCompanion snap(String key, String asOf, int minor) =>
          BalanceSnapshotsCompanion(
            bank: const Value('HDFC Bank'),
            accountLast4: const Value('1234'),
            asOf: Value(asOf),
            balanceMinor: Value(minor),
            source: const Value('transaction'),
            smsKey: Value(key),
          );
      await db.accountsDao.addSnapshots([
        snap('s2', '2026-11-10T10:00:00', 500),
      ]);
      await db.accountsDao.addSnapshots([
        snap('s1', '2026-11-01T10:00:00', 100),
      ]); // older: history only
      await db.accountsDao.addSnapshots([
        snap('s2', '2026-11-10T10:00:00', 500),
      ]); // repeat: ignored
      final acc = (await db.accountsDao.watchAll().first).single;
      expect(
        [acc.latestBalanceMinor, acc.balanceAsOf],
        [500, '2026-11-10T10:00:00'],
      );
      expect(
        (await db.accountsDao.watchHistory('HDFC Bank', '1234').first).map(
          (s) => s.balanceMinor,
        ),
        [100, 500],
      );
    });

    test('sms log knows which SMS were already processed', () async {
      const sms = Sms(body: 'b', sender: 'VM-HDFCBK-S', timestampMs: 5);
      await db.smsLogDao.putAll([
        EngineMapper.smsLog(
          sms,
          smsKey: 'k1',
          status: SmsStatus.rejected,
          reason: 'otp',
          nowMs: 1,
        ),
        EngineMapper.smsLog(
          sms,
          smsKey: 'k2',
          status: SmsStatus.txn,
          txnId: 'k2',
          nowMs: 1,
        ),
      ]);
      expect(await db.smsLogDao.knownKeys(['k1', 'k3']), {'k1'});
      expect(await db.smsLogDao.watchStatusCounts().first, {
        'rejected': 1,
        'txn': 1,
      });
      expect(await db.smsLogDao.latestTimestampMs(), 5);
    });

    test('settings are typed with defaults', () async {
      final s = SettingsRepository(db);
      expect(await s.getBool(SettingKeys.onboardingCompleted), isFalse);
      await s.setBool(SettingKeys.onboardingCompleted, value: true);
      await s.setString(SettingKeys.userName, 'Test User');
      expect(await s.getBool(SettingKeys.onboardingCompleted), isTrue);
      expect(await s.getString(SettingKeys.userName), 'Test User');
      await s.setString(SettingKeys.userName, null);
      expect(await s.getString(SettingKeys.userName), isNull);
    });
  });
}
