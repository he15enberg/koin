import 'dart:convert';

import '../db/app_database.dart';

/// Setting keys. Values are stored as JSON.
abstract final class SettingKeys {
  static const onboardingCompleted = 'onboarding_completed';
  static const personalInfoCompleted = 'personal_info_completed';
  static const smsImportCompleted = 'sms_import_completed';
  static const needsReimport = 'needs_reimport';
  static const lastInboxScanMs = 'last_inbox_scan_ms';
  static const engineVersion = 'engine_version';
  static const userName = 'user_name';
  static const phoneNumber = 'phone_number';
  static const smsPermissionGranted = 'sms_permission_granted';
  static const notificationPermissionGranted =
      'notification_permission_granted';
  static const profileImagePath = 'profile_image_path';
  static const themeMode = 'theme_mode'; // system | light | dark
  static const locationTagging = 'location_tagging';
}

/// Typed settings with defaults.
class SettingsRepository {
  SettingsRepository(this._db);

  final KoinDatabase _db;

  Future<bool> getBool(String key, {bool fallback = false}) async =>
      _decode<bool>(await _db.settingsDao.read(key)) ?? fallback;

  Future<void> setBool(String key, {required bool value}) =>
      _db.settingsDao.write(key, jsonEncode(value));

  Stream<bool> watchBool(String key, {bool fallback = false}) =>
      _db.settingsDao.watch(key).map((v) => _decode<bool>(v) ?? fallback);

  Future<int?> getInt(String key) async =>
      _decode<int>(await _db.settingsDao.read(key));

  Future<void> setInt(String key, int value) =>
      _db.settingsDao.write(key, jsonEncode(value));

  Future<String?> getString(String key) async =>
      _decode<String>(await _db.settingsDao.read(key));

  Future<void> setString(String key, String? value) => value == null
      ? _db.settingsDao.remove(key)
      : _db.settingsDao.write(key, jsonEncode(value));

  Stream<String?> watchString(String key) =>
      _db.settingsDao.watch(key).map(_decode<String>);

  static T? _decode<T>(String? raw) {
    if (raw == null) return null;
    final v = jsonDecode(raw);
    return v is T ? v : null;
  }
}
