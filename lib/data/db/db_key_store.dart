import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Holds the database encryption key in the platform keystore (Android Keystore / iOS Keychain).
///
/// The key is 32 random bytes made once on first launch. It never leaves the device and is never logged.
/// If it is lost (app data cleared), the DB can't be opened; the app then deletes it and re-imports from SMS.
class DbKeyStore {
  DbKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _name = 'koin_db_key_v1';
  final FlutterSecureStorage _storage;

  /// Returns the stored key, creating it on first use. 64 lower-case hex characters.
  Future<String> readOrCreate() async {
    final existing = await _storage.read(key: _name);
    if (existing != null && existing.length == 64) return existing;
    final key = generate();
    await _storage.write(key: _name, value: key);
    return key;
  }

  /// A fresh 256-bit key as hex.
  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    return List.generate(
      32,
      (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
