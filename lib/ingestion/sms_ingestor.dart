import 'dart:async';
import 'dart:isolate';

import 'package:koin_engine/koin_engine.dart';

import '../data/db/app_database.dart';
import '../data/mappers/engine_mapper.dart';
import '../data/models/read_models.dart';
import '../data/repositories/settings_repository.dart';
import '../utils/logging/logger.dart';

/// Where a batch of SMS came from. See `sms_log.origin`.
enum SmsOrigin { inbox, live }

enum IngestPhase { reading, parsing, reconciling, saving, done }

/// Progress for the SMS loader screen.
class IngestProgress {
  const IngestProgress(this.phase, {this.done = 0, this.total = 0});

  final IngestPhase phase;
  final int done;
  final int total;

  double? get fraction => total == 0 ? null : done / total;

  @override
  String toString() => 'IngestProgress(${phase.name} $done/$total)';
}

/// What one ingest run did.
class IngestReport {
  const IngestReport({
    this.received = 0,
    this.skipped = 0,
    this.transactions = 0,
    this.duplicates = 0,
    this.bills = 0,
    this.balances = 0,
    this.rejected = 0,
    this.errors = 0,
  });

  /// SMS handed in.
  final int received;

  /// Personal numbers, already-processed SMS and inbox copies of live SMS.
  final int skipped;

  /// New transactions saved.
  final int transactions;
  final int duplicates;
  final int bills;
  final int balances;

  /// Bank SMS that are not transactions (OTP, promo, failed…). Non-bank SMS are not counted or stored.
  final int rejected;
  final int errors;

  @override
  String toString() =>
      'IngestReport(received: $received, skipped: $skipped, txns: $transactions, dups: $duplicates, '
      'bills: $bills, balances: $balances, rejected: $rejected, errors: $errors)';
}

/// SMS -> koin_engine -> database. The only code in the app that calls the engine.
///
/// Idempotent: the same SMS (by `sms_key`) is never processed twice, and the inbox copy of an SMS already
/// handled live is recognised as an echo. Runs are serialised, so the importer and live SMS never interleave.
class SmsIngestor {
  SmsIngestor(this._db, {int Function()? clock})
    : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final KoinDatabase _db;
  final int Function() _clock;
  Future<void> _tail = Future.value();

  /// Batches at least this big are parsed on a background isolate.
  static const isolateThreshold = 40;
  static const _chunk = 400;

  /// How far back stored transactions are reconciled against new ones.
  static const reconcileWindow = Duration(days: 7);

  /// Max time difference between a live SMS (SMS-centre time) and its inbox copy (receive time).
  static const echoWindow = Duration(minutes: 15);

  static final _phoneNumber = RegExp(r'^\+?[\d\s()-]{6,}$');

  Future<IngestReport> ingest(
    List<Sms> batch, {
    SmsOrigin origin = SmsOrigin.inbox,
    void Function(IngestProgress)? onProgress,
    bool reparse = false,
  }) {
    final run = _tail.then((_) => _ingest(batch, origin, onProgress, reparse));
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<IngestReport> _ingest(
    List<Sms> batch,
    SmsOrigin origin,
    void Function(IngestProgress)? onProgress,
    bool reparse,
  ) async {
    final now = _clock();
    var skipped = 0;

    // 1. drop personal numbers, repeats in this batch, and SMS already processed
    final byKey = <String, Sms>{};
    for (final s in batch) {
      if (s.body.trim().isEmpty || _phoneNumber.hasMatch(s.sender.trim())) {
        skipped++;
        continue;
      }
      if (byKey.putIfAbsent(smsKey(s), () => s) != s) skipped++;
    }
    // reparse (new engine version): run already-processed SMS again; stored transactions get their engine
    // fields refreshed (user edits are kept). Inbox copies of live SMS stay skipped, or they would double up.
    final known = await _db.smsLogDao.knownKeys(
      byKey.keys,
      onlyStatuses: reparse ? {SmsStatus.echo} : null,
    );
    skipped += known.length;
    byKey.removeWhere((k, _) => known.contains(k));

    // 2. inbox copies of SMS already handled live (and the reverse)
    final logs = <SmsLogCompanion>[];
    final echoes = await _matchEchoes(byKey, origin);
    for (final e in echoes.entries) {
      final s = byKey.remove(e.key)!;
      logs.add(
        EngineMapper.smsLog(
          s,
          smsKey: e.key,
          status: SmsStatus.echo,
          reason: 'echo:${e.value.smsKey}',
          txnId: e.value.txnId,
          origin: origin.name,
          nowMs: now,
        ),
      );
      skipped++;
    }

    // 3. parse
    final items = byKey.entries.toList();
    final parsed = <_Parsed>[];
    onProgress?.call(IngestProgress(IngestPhase.parsing, total: items.length));
    for (var i = 0; i < items.length; i += _chunk) {
      final chunk = items.sublist(
        i,
        i + _chunk > items.length ? items.length : i + _chunk,
      );
      final input = [for (final e in chunk) (e.key, e.value)];
      parsed.addAll(
        chunk.length >= isolateThreshold
            ? await _parseInIsolate(input)
            : _parseChunk(input),
      );
      onProgress?.call(
        IngestProgress(
          IngestPhase.parsing,
          done: parsed.length,
          total: items.length,
        ),
      );
    }

    final newTxns = <KoinTransaction>[];
    final bills = <BillsCompanion>[];
    final snapshots = <BalanceSnapshotsCompanion>[];
    var rejected = 0, errors = 0;
    for (final p in parsed) {
      final r = p.result;
      String status;
      String? reason;
      if (r == null) {
        status = SmsStatus.error;
        errors++;
        AppLogger.error(
          'Engine failed on an SMS from ${p.sms.sender}',
        ); // never log the body
      } else if (r.isTransaction) {
        newTxns.add(r.transaction!);
        continue; // logged after reconcile
      } else if (r.bill != null) {
        status = SmsStatus.bill;
        bills.add(
          EngineMapper.billToCompanion(r.bill!, nowMs: now, smsKey: p.key),
        );
      } else if (r.balance != null) {
        status = SmsStatus.balance;
        snapshots.add(
          EngineMapper.snapshotToCompanion(r.balance!, smsKey: p.key),
        );
      } else if (r.rejection!.bank != null) {
        status = SmsStatus.rejected;
        reason = r.rejection!.reason.wire;
        rejected++;
      } else {
        continue; // not a bank SMS: nothing stored (privacy), re-checked cheaply on a re-scan
      }
      logs.add(
        EngineMapper.smsLog(
          p.sms,
          smsKey: p.key,
          status: status,
          reason: reason,
          origin: origin.name,
          nowMs: now,
        ),
      );
    }

    // 4. reconcile against the last days already stored
    onProgress?.call(const IngestProgress(IngestPhase.reconciling));
    var transactions = 0, duplicates = 0;
    final upserts = <TransactionsCompanion>[];
    final merges = <(String drop, String keep, String reason)>[];
    if (newTxns.isNotEmpty) {
      final oldest = newTxns
          .map((t) => EngineMapper.txnAtMs(t.txnDate, t.smsTimestampMs))
          .reduce((a, b) => a < b ? a : b);
      final existingRows = await _db.transactionsDao.rowsSince(
        oldest - reconcileWindow.inMilliseconds,
      );
      // Rows being parsed again (reparse) are not "existing": the fresh parse replaces them. Otherwise the
      // engine would see the stored copy and the new copy as the same SMS and drop one of them.
      final reparsing = {for (final t in newTxns) t.txnId};
      final stored = <String, KoinTransaction>{
        for (final r in existingRows) r.txnId: EngineMapper.fromRow(r),
      };
      final existing = {
        for (final e in stored.entries)
          if (!reparsing.contains(e.key)) e.key: e.value,
      };
      final userName = await SettingsRepository(
        _db,
      ).getString(SettingKeys.userName);
      final engine = KoinEngine();
      final rec = engine.reconcile(
        newTxns,
        existing: existing.values.toList(),
        ownNames: {
          if (userName != null && userName.trim().isNotEmpty)
            userName.trim().toUpperCase(),
        },
      );
      final smsById = {for (final p in parsed) p.key: p.sms};

      // categorise after reconcile, like the reference pipeline: self-transfers and bank fixes change it
      final kept = [
        for (final t in rec.kept) t.copyWith(category: engine.categorize(t)),
      ];
      for (final t in kept) {
        final old = stored[t.txnId];
        if (old == null) {
          transactions++;
          upserts.add(EngineMapper.toCompanion(t, nowMs: now));
          logs.add(
            EngineMapper.smsLog(
              smsById[t.txnId]!,
              smsKey: t.txnId,
              status: SmsStatus.txn,
              txnId: t.txnId,
              origin: origin.name,
              nowMs: now,
            ),
          );
        } else if (!_sameEngineData(old, t)) {
          upserts.add(
            EngineMapper.toCompanion(t, nowMs: now),
          ); // e.g. merged reference / now a self-transfer
        }
      }
      for (final d in rec.duplicates) {
        final t = d.transaction;
        final into = t.duplicateOf!;
        if (stored.containsKey(t.txnId)) {
          if (t.txnId == into) continue;
          merges.add((
            t.txnId,
            into,
            d.reason.wire,
          )); // a stored row lost to a better copy
        } else {
          duplicates++;
          logs.add(
            EngineMapper.smsLog(
              smsById[t.txnId]!,
              smsKey: t.txnId,
              status: SmsStatus.duplicate,
              reason: d.reason.wire,
              txnId: into,
              origin: origin.name,
              nowMs: now,
            ),
          );
        }
      }
      final newKept = [
        for (final t in kept)
          if (!stored.containsKey(t.txnId)) t,
      ];
      for (final b in engine.balances(newKept)) {
        snapshots.add(EngineMapper.snapshotToCompanion(b));
      }
    }

    // 5. one write
    onProgress?.call(const IngestProgress(IngestPhase.saving));
    await _db.transaction(() async {
      await _db.transactionsDao.upsertAll(upserts);
      for (final (drop, keep, why) in merges) {
        await _db.transactionsDao.mergeInto(drop, keep);
        await _db.smsLogDao.setStatus(
          drop,
          SmsStatus.duplicate,
          reason: why,
          txnId: keep,
        );
      }
      await _db.smsLogDao.putAll(logs);
      await _db.billsDao.upsertAll(bills);
      for (final c in upserts) {
        final last4 = c.accountLast4.value;
        if (last4 != null) {
          await _db.accountsDao.ensure(
            c.bank.value,
            last4,
            kind: c.type.value == TxnType.creditCard.wire ? 'card' : 'savings',
          );
        }
      }
      if (snapshots.isNotEmpty) await _db.accountsDao.addSnapshots(snapshots);
    });

    final report = IngestReport(
      received: batch.length,
      skipped: skipped,
      transactions: transactions,
      duplicates: duplicates + merges.length,
      bills: bills.length,
      balances: snapshots.length,
      rejected: rejected,
      errors: errors,
    );
    onProgress?.call(
      IngestProgress(IngestPhase.done, done: items.length, total: items.length),
    );
    return report;
  }

  /// key of an incoming SMS -> the stored SMS (other origin) it is a copy of. Each stored SMS pairs at most once.
  Future<Map<String, SmsLogRow>> _matchEchoes(
    Map<String, Sms> byKey,
    SmsOrigin origin,
  ) async {
    if (byKey.isEmpty) return {};
    final ts = byKey.values.map((s) => s.timestampMs);
    final w = echoWindow.inMilliseconds;
    final other = origin == SmsOrigin.inbox ? SmsOrigin.live : SmsOrigin.inbox;
    final candidates = await _db.smsLogDao.rowsInRange(
      other.name,
      ts.reduce((a, b) => a < b ? a : b) - w,
      ts.reduce((a, b) => a > b ? a : b) + w,
    );
    if (candidates.isEmpty) return {};
    final claimed = await _db.smsLogDao.claimedEchoes();
    final pool = <String, List<SmsLogRow>>{};
    for (final c in candidates) {
      if (claimed.contains(c.smsKey) || c.status == SmsStatus.echo) continue;
      pool.putIfAbsent(_fingerprint(c.sender, c.body), () => []).add(c);
    }
    final out = <String, SmsLogRow>{};
    for (final e in byKey.entries) {
      final list = pool[_fingerprint(e.value.sender, e.value.body)];
      if (list == null) continue;
      final i = list.indexWhere(
        (c) => (c.timestampMs - e.value.timestampMs).abs() <= w,
      );
      if (i >= 0) out[e.key] = list.removeAt(i);
    }
    return out;
  }

  static final _ws = RegExp(r'\s+');

  /// Live multi-part SMS are re-joined with trimmed parts, so whitespace is ignored.
  static String _fingerprint(String sender, String body) =>
      '${sender.trim().toUpperCase()}|${body.replaceAll(_ws, '')}';

  static bool _sameEngineData(KoinTransaction a, KoinTransaction b) {
    final x = a.toJson(), y = b.toJson();
    for (final k in const ['sms_id', 'duplicate_of']) {
      x.remove(k);
      y.remove(k);
    }
    return x.toString() == y.toString();
  }
}

class _Parsed {
  const _Parsed(this.key, this.sms, this.result);

  final String key;
  final Sms sms;

  /// Null when the engine threw on this SMS (stored as `error`, retried next import).
  final ParseResult? result;
}

/// Top-level so the closure captures only [items] (it must be sendable to the isolate).
Future<List<_Parsed>> _parseInIsolate(List<(String, Sms)> items) =>
    Isolate.run(() => _parseChunk(items));

/// Parses SMS. Top-level so it can run on another isolate.
List<_Parsed> _parseChunk(List<(String, Sms)> items) {
  final engine = KoinEngine();
  return [
    for (final (key, sms) in items) _Parsed(key, sms, _parseOne(engine, sms)),
  ];
}

ParseResult? _parseOne(KoinEngine engine, Sms sms) {
  try {
    return engine.parse(sms);
  } catch (_) {
    return null;
  }
}
