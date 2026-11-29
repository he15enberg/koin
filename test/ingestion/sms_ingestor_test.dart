import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/models/read_models.dart';
import 'package:koin/data/repositories/settings_repository.dart';
import 'package:koin/data/repositories/transaction_repository.dart';
import 'package:koin/ingestion/ingestion_service.dart';
import 'package:koin/ingestion/sms_ingestor.dart';
import 'package:koin/ingestion/sms_source.dart';
import 'package:koin_engine/koin_engine.dart';

/// The engine's golden unit SMS (synthetic / scrubbed test data, already in the repo).
List<Sms> goldenSms() => [
  for (final line in File(
    'packages/koin_engine/test/golden/parse_unit.jsonl',
  ).readAsLinesSync())
    if (line.trim().isNotEmpty)
      () {
        final j =
            (jsonDecode(line) as Map<String, Object?>)['in']
                as Map<String, Object?>;
        return Sms(
          body: j['body']! as String,
          sender: j['sender']! as String,
          timestampMs: (j['ts']! as num).toInt(),
        );
      }(),
];

const _t0 = 1764000000000; // a fixed instant in Nov 2025

Sms debit(String body, {int at = _t0, String sender = 'VM-HDFCBK-S'}) =>
    Sms(body: body, sender: sender, timestampMs: at);

const _upi =
    'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 24/11/25 Ref 5123456 Not You? Call bank';

class FakeSmsSource implements SmsSource {
  FakeSmsSource(this.inbox);

  List<Sms> inbox;
  int? lastSince;
  void Function(Sms)? listener;

  @override
  Future<List<Sms>> readInbox({int? sinceMs}) async {
    lastSince = sinceMs;
    return [
      for (final s in inbox)
        if (sinceMs == null || s.timestampMs > sinceMs) s,
    ];
  }

  @override
  void listen(void Function(Sms sms) onSms) => listener = onSms;
}

void main() {
  late KoinDatabase db;
  late SmsIngestor ingestor;

  setUp(() {
    db = KoinDatabase(NativeDatabase.memory());
    ingestor = SmsIngestor(db);
  });
  tearDown(() => db.close());

  Future<int> txnCount() => db.transactionsDao.count();

  test(
    'golden SMS: stored transactions equal the engine parse + reconcile output',
    () async {
      final sms = goldenSms();
      final phases = <IngestPhase>{};
      final report = await ingestor.ingest(
        sms,
        onProgress: (p) => phases.add(p.phase),
      );

      final engine = KoinEngine();
      final unique = {for (final s in sms) smsKey(s): s}.values;
      final txns = [for (final s in unique) ?engine.parse(s).transaction];
      final rec0 = engine.reconcile(txns);
      final rec = (
        kept: [
          for (final t in rec0.kept) t.copyWith(category: engine.categorize(t)),
        ],
        duplicates: rec0.duplicates,
      );

      expect(await txnCount(), rec.kept.length);
      expect(report.transactions, rec.kept.length);
      expect(report.duplicates, rec.duplicates.length);
      expect(report.errors, 0);
      expect(
        phases,
        containsAll(IngestPhase.values.where((p) => p != IngestPhase.reading)),
      );

      final stored = {
        for (final r in await db.transactionsDao.rowsSince(0)) r.txnId: r,
      };
      for (final t in rec.kept) {
        expect(stored[t.txnId]?.amountMinor, t.amount.minor, reason: t.smsBody);
        expect(stored[t.txnId]?.category, t.category, reason: t.smsBody);
        expect(stored[t.txnId]?.type, t.type.wire, reason: t.smsBody);
      }
    },
  );

  test(
    're-importing the same inbox changes nothing and keeps user edits',
    () async {
      final sms = goldenSms();
      await ingestor.ingest(sms);
      final before = await txnCount();
      final anyId = (await db.transactionsDao.rowsSince(0)).first.txnId;
      await TransactionRepository(db).setNotes(anyId, 'mine');

      final again = await ingestor.ingest(sms);
      expect(again.transactions, 0);
      expect(again.duplicates, 0);
      expect(await txnCount(), before);
      expect(
        (await TransactionRepository(db).watchById(anyId).first)!.row.notes,
        'mine',
      );
    },
  );

  test(
    'the inbox copy of a live SMS is an echo, not a second transaction',
    () async {
      await ingestor.ingest([debit(_upi)], origin: SmsOrigin.live);
      expect(await txnCount(), 1);

      // inbox: receive time 40 s later, multipart join differences in whitespace
      final inbox = debit(
        _upi.replaceFirst('To SWIGGY', 'To  SWIGGY'),
        at: _t0 + 40000,
      );
      final r = await ingestor.ingest([inbox]);
      expect(r.transactions, 0);
      expect(r.skipped, 1);
      expect(await txnCount(), 1);
      expect(await db.smsLogDao.watchStatusCounts().first, {
        SmsStatus.txn: 1,
        SmsStatus.echo: 1,
      });
    },
  );

  test('two genuine identical SMS each pair with their own live copy', () async {
    const body =
        'Rs.10.00 debited from A/c XX1234 on 24-11-25 to VPA tea.stall@okicici. -HDFC Bank';
    await ingestor.ingest([
      debit(body),
      debit(body, at: _t0 + 60000),
    ], origin: SmsOrigin.live);
    final live = await txnCount();
    await ingestor.ingest([
      debit(body, at: _t0 + 5000),
      debit(body, at: _t0 + 65000),
    ]);
    expect(await txnCount(), live);
    expect((await db.smsLogDao.watchStatusCounts().first)[SmsStatus.echo], 2);
  });

  test('personal numbers and non-bank senders are never stored', () async {
    final r = await ingestor.ingest([
      const Sms(
        body: 'Rs.500 sent to you',
        sender: '+919876500000',
        timestampMs: _t0,
      ),
      const Sms(
        body: 'Your OTP is 4321 for login',
        sender: 'VM-SWIGGY-S',
        timestampMs: _t0,
      ),
    ]);
    expect(r.skipped, 1);
    expect(await txnCount(), 0);
    expect(await db.smsLogDao.watchStatusCounts().first, isEmpty);
  });

  test(
    'bank OTPs are logged as rejected with the reason; accounts are created',
    () async {
      await ingestor.ingest([
        debit(
          '123456 is your OTP for txn of Rs.500 at AMAZON on HDFC Bank card 1234. Do not share.',
        ),
        debit(_upi),
      ]);
      final rejected = await db.smsLogDao
          .watchByStatus(SmsStatus.rejected)
          .first;
      expect(rejected.single.reason, 'otp');
      final acc = await db.accountsDao.watchAll().first;
      expect(acc.map((a) => '${a.bank}/${a.accountLast4}'), ['HDFC Bank/1234']);
    },
  );

  test('concurrent runs are serialised (no double insert)', () async {
    await Future.wait([
      ingestor.ingest([debit(_upi)]),
      ingestor.ingest([debit(_upi)]),
    ]);
    expect(await txnCount(), 1);
  });

  group('reparse after an engine update', () {
    test(
      'refreshes old engine output, keeps user edits, adds nothing',
      () async {
        await ingestor.ingest([debit(_upi)]);
        final id = (await db.transactionsDao.rowsSince(0)).single.txnId;
        // pretend an older engine stored worse data
        await (db.update(
          db.transactions,
        )..where((t) => t.txnId.equals(id))).write(
          const TransactionsCompanion(
            payee: Value(null),
            category: Value('Other'),
          ),
        );
        await TransactionRepository(db).setNotes(id, 'mine');

        expect(
          (await ingestor.ingest([debit(_upi)])).transactions,
          0,
        ); // normal scan skips it
        expect((await db.transactionsDao.rowsSince(0)).single.payee, isNull);

        final r = await ingestor.ingest([debit(_upi)], reparse: true);
        expect(r.transactions, 0);
        final row = (await db.transactionsDao.rowsSince(0)).single;
        expect(row.payee, 'Swiggy');
        expect(row.category, 'Food & Drinks');
        expect(row.notes, 'mine');
      },
    );

    test('inbox copies of live SMS are still skipped', () async {
      await ingestor.ingest([debit(_upi)], origin: SmsOrigin.live);
      await ingestor.ingest([debit(_upi, at: _t0 + 30000)]); // echo
      await ingestor.ingest([debit(_upi, at: _t0 + 30000)], reparse: true);
      expect(await txnCount(), 1);
    });

    test('catch-up re-parses once per engine version', () async {
      final src = FakeSmsSource([debit(_upi)]);
      final svc = IngestionService(db: db, source: src, ingestor: ingestor);
      final settings = SettingsRepository(db);
      await svc.importInbox();
      expect(
        await settings.getInt(SettingKeys.engineVersion),
        koinEngineVersion,
      );

      await settings.setInt(SettingKeys.engineVersion, koinEngineVersion - 1);
      await svc.catchUp();
      expect(src.lastSince, isNull); // full re-parse
      expect(
        await settings.getInt(SettingKeys.engineVersion),
        koinEngineVersion,
      );

      await svc.catchUp();
      expect(src.lastSince, isNotNull); // back to incremental
      expect(await txnCount(), 1);
    });
  });

  group('IngestionService', () {
    test(
      'first import marks completion; catch-up reads only recent SMS',
      () async {
        final src = FakeSmsSource([debit(_upi)]);
        final svc = IngestionService(db: db, source: src, ingestor: ingestor);
        final settings = SettingsRepository(db);

        final r = await svc.importInbox();
        expect(r.transactions, 1);
        expect(src.lastSince, isNull);
        expect(await settings.getBool(SettingKeys.smsImportCompleted), isTrue);
        expect(svc.progress.value, isNull);

        final last = (await settings.getInt(SettingKeys.lastInboxScanMs))!;
        await svc.catchUp();
        expect(
          src.lastSince,
          last - IngestionService.catchUpOverlap.inMilliseconds,
        );
        expect(await txnCount(), 1);
      },
    );

    test('live listener is registered once and saves new SMS', () async {
      final src = FakeSmsSource([]);
      final svc = IngestionService(db: db, source: src, ingestor: ingestor)
        ..startLive();
      final first = src.listener;
      svc.startLive();
      expect(src.listener, same(first));

      src.listener!(debit(_upi));
      await pumpEventQueue();
      await ingestor.ingest(const []); // wait for the queued run
      expect(await txnCount(), 1);
      expect(svc.lastReport.value?.transactions, 1);
    });
  });
}
