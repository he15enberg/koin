import 'dart:ui';

import 'package:another_telephony/telephony.dart' as tel;

import '../data/db/app_database.dart';
import '../data/db/db_key_store.dart';
import '../utils/logging/logger.dart';
import 'sms_ingestor.dart';
import 'sms_source.dart';

/// Runs on a headless isolate when an SMS arrives while the app is closed or in the background.
///
/// Android wakes the app through the SMS_RECEIVED broadcast (no foreground service or persistent
/// notification needed). It opens the shared encrypted DB, ingests the one SMS and closes it again.
@pragma('vm:entry-point')
Future<void> onBackgroundSms(tel.SmsMessage message) async {
  DartPluginRegistrant.ensureInitialized();
  final sms = TelephonySmsSource.toSms(message);
  if (sms == null) return;
  KoinDatabase? db;
  try {
    db = KoinDatabase.open(hexKey: await DbKeyStore().readOrCreate());
    final r = await SmsIngestor(db).ingest([sms], origin: SmsOrigin.live);
    AppLogger.info('Background SMS: $r'); // counts only, never the SMS text
  } catch (e, st) {
    AppLogger.error('Background SMS ingest failed', e, st);
  } finally {
    await db?.close();
  }
}
