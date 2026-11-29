import 'package:get/get.dart';
import 'package:koin_engine/koin_engine.dart' show Sms, koinEngineVersion;

import '../data/db/app_database.dart';
import '../data/repositories/settings_repository.dart';
import '../utils/logging/logger.dart';
import 'sms_ingestor.dart';
import 'sms_source.dart';

/// Wires the SMS source to the ingestor: first-run import, catch-up on app open, and live SMS.
class IngestionService extends GetxService {
  IngestionService({
    required KoinDatabase db,
    SmsSource? source,
    SmsIngestor? ingestor,
  }) : _source = source ?? TelephonySmsSource(),
       _ingestor = ingestor ?? SmsIngestor(db),
       _settings = SettingsRepository(db);

  static IngestionService get instance => Get.find();

  final SmsSource _source;
  final SmsIngestor _ingestor;
  final SettingsRepository _settings;

  /// Re-read this much before the last scan, so SMS that landed in the inbox late are not missed.
  static const catchUpOverlap = Duration(days: 2);

  /// Latest import progress (for the SMS loader screen); null when idle.
  final progress = Rxn<IngestProgress>();
  final lastReport = Rxn<IngestReport>();
  bool _listening = false;

  bool get isListening => _listening;

  /// Full inbox import (first run, or "re-scan" in settings). User edits are kept.
  Future<IngestReport> importInbox() => _scan(sinceMs: null);

  /// Only SMS since the last scan (minus an overlap). Run on every app start.
  /// After an engine update, the whole inbox is parsed again once instead.
  Future<IngestReport> catchUp() async {
    if (await _settings.getInt(SettingKeys.engineVersion) !=
        koinEngineVersion) {
      return _scan(sinceMs: null, reparse: true);
    }
    final last = await _settings.getInt(SettingKeys.lastInboxScanMs);
    return _scan(
      sinceMs: last == null ? null : last - catchUpOverlap.inMilliseconds,
    );
  }

  Future<IngestReport> _scan({
    required int? sinceMs,
    bool reparse = false,
  }) async {
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    progress.value = const IngestProgress(IngestPhase.reading);
    try {
      final inbox = await _source.readInbox(sinceMs: sinceMs);
      final report = await _ingestor.ingest(
        inbox,
        onProgress: (p) => progress.value = p,
        reparse: reparse,
      );
      await _settings.setInt(SettingKeys.lastInboxScanMs, startedAt);
      if (sinceMs == null) {
        await _settings.setInt(SettingKeys.engineVersion, koinEngineVersion);
      }
      if (sinceMs == null) {
        await _settings.setBool(SettingKeys.smsImportCompleted, value: true);
      }
      lastReport.value = report;
      AppLogger.info('SMS import: $report');
      return report;
    } finally {
      progress.value = null;
    }
  }

  /// Starts live SMS handling once. Safe to call repeatedly.
  void startLive() {
    if (_listening) return;
    _source.listen(_onLiveSms);
    _listening = true;
  }

  Future<void> _onLiveSms(Sms sms) async {
    try {
      final r = await _ingestor.ingest([sms], origin: SmsOrigin.live);
      lastReport.value = r;
      AppLogger.info('Live SMS: $r'); // counts only, never the SMS text
    } catch (e, st) {
      AppLogger.error('Live SMS ingest failed', e, st);
    }
  }
}
