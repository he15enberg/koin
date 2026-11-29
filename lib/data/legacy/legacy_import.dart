import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../utils/logging/logger.dart';
import '../services/settings_service.dart';

/// One-time move from the old sqflite `koin.db` (before the engine port).
///
/// Only the onboarding flags and profile are carried over. Old transactions are dropped: they came from the
/// old parser, and a fresh SMS import with the new engine replaces them. The old file is deleted afterwards.
abstract final class LegacyImport {
  /// Where sqflite kept it on Android: `<app data>/databases/koin.db`.
  static Future<File> oldFile() async => File(
    p.join(
      (await getApplicationSupportDirectory()).parent.path,
      'databases',
      'koin.db',
    ),
  );

  static Future<void> run(SettingsService settings, {File? file}) async {
    final f = file ?? await oldFile();
    if (!f.existsSync()) return;
    try {
      final old = readSettings(f);
      if (old != null) {
        await settings.update(
          (_) => old.copyWith(smsImportCompleted: false),
        ); // re-import with the new engine
      }
      AppLogger.info('Imported settings from the old database');
    } catch (e, st) {
      AppLogger.error('Old database could not be read; starting fresh', e, st);
    } finally {
      for (final suffix in ['', '-journal', '-wal', '-shm']) {
        final x = File('${f.path}$suffix');
        if (x.existsSync()) x.deleteSync();
      }
    }
  }

  /// The old single settings row, or null if there is none.
  static AppSettings? readSettings(File f) {
    final db = sqlite3.open(f.path, mode: OpenMode.readOnly);
    try {
      final rows = db.select('SELECT * FROM settings WHERE id = 0');
      if (rows.isEmpty) return null;
      final r = rows.first;
      bool flag(String k) => (r[k] as int? ?? 0) == 1;
      return AppSettings(
        onboardingCompleted: flag('onboarding_completed'),
        personalInfoCompleted: flag('personal_info_completed'),
        smsPermissionGranted: flag('sms_contact_granted'),
        notificationPermissionGranted: flag('notification_granted'),
        smsImportCompleted: flag('sms_processing_completed'),
        userName: r['username'] as String?,
        phoneNumber: r['phone_number'] as String?,
        profileImagePath: r['profile_image_path'] as String?,
      );
    } finally {
      db.close();
    }
  }
}
