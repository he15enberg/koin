import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/legacy/legacy_import.dart';
import 'package:koin/data/repositories/settings_repository.dart';
import 'package:koin/data/services/settings_service.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late KoinDatabase db;
  setUp(() => db = KoinDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('settings persist across a reload', () async {
    final s = await SettingsService(SettingsRepository(db)).load();
    expect(s.value.onboardingCompleted, isFalse);
    await s.update(
      (x) => x.copyWith(onboardingCompleted: true, userName: 'Test User'),
    );
    final again = await SettingsService(SettingsRepository(db)).load();
    expect(again.value.onboardingCompleted, isTrue);
    expect(again.value.userName, 'Test User');
    await again.update((x) => x.copyWith(userName: null));
    expect(
      (await SettingsService(SettingsRepository(db)).load()).value.userName,
      isNull,
    );
  });

  test(
    'old sqflite settings are imported once, import re-runs, file is deleted',
    () async {
      final dir = Directory.systemTemp.createTempSync('koin_legacy_');
      final f = File('${dir.path}/koin.db');
      final old = sqlite3.open(f.path)
        ..execute('''
        CREATE TABLE settings (id INTEGER PRIMARY KEY, onboarding_completed INTEGER, personal_info_completed INTEGER,
          sms_contact_granted INTEGER, notification_granted INTEGER, location_granted INTEGER,
          sms_processing_completed INTEGER, username TEXT, phone_number TEXT, profile_image_path TEXT);
        INSERT INTO settings VALUES (0, 1, 1, 1, 0, 0, 1, 'Test User', '9000000000', NULL);
      ''')
        ..close();
      expect(old, isNotNull);

      final s = await SettingsService(SettingsRepository(db)).load();
      await LegacyImport.run(s, file: f);

      expect(s.value.onboardingCompleted, isTrue);
      expect(s.value.smsPermissionGranted, isTrue);
      expect(s.value.notificationPermissionGranted, isFalse);
      expect(s.value.userName, 'Test User');
      expect(
        s.value.smsImportCompleted,
        isFalse,
      ); // re-import with the new engine
      expect(f.existsSync(), isFalse);
      dir.deleteSync(recursive: true);
    },
  );
}
