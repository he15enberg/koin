import 'package:get/get.dart';

import 'data/db/app_database.dart';
import 'data/db/db_key_store.dart';
import 'data/legacy/legacy_import.dart';
import 'data/repositories/account_repository.dart';
import 'data/repositories/bill_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/sms_log_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/services/settings_service.dart';
import 'ingestion/ingestion_service.dart';
import 'utils/logging/logger.dart';

/// Opens the database and registers the app-wide services, in dependency order.
abstract final class AppBootstrap {
  static Future<void> init() async {
    final db = await _openDatabase();
    Get
      ..put<KoinDatabase>(db, permanent: true)
      ..put(TransactionRepository(db), permanent: true)
      ..put(AccountRepository(db), permanent: true)
      ..put(BillRepository(db), permanent: true)
      ..put(SmsLogRepository(db), permanent: true);
    final settings = await SettingsService(SettingsRepository(db)).load();
    Get.put(settings, permanent: true);
    await LegacyImport.run(settings);
    Get.put(IngestionService(db: db), permanent: true);
  }

  /// Opens the encrypted DB. If it can't be unlocked (key lost after the app's keystore data was cleared),
  /// the file is deleted and a fresh one is created; the data is re-imported from SMS.
  static Future<KoinDatabase> _openDatabase() async {
    final key = await DbKeyStore().readOrCreate();
    var db = KoinDatabase.open(hexKey: key);
    try {
      await db.customSelect('SELECT 1').get();
      return db;
    } catch (e, st) {
      AppLogger.error('Database could not be unlocked; recreating it', e, st);
      await db.close();
      final f = await KoinDatabase.file();
      if (f.existsSync()) f.deleteSync();
      db = KoinDatabase.open(hexKey: key);
      await db.customSelect('SELECT 1').get();
      return db;
    }
  }
}
