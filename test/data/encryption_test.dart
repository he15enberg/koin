import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koin/data/db/app_database.dart';
import 'package:koin/data/db/db_key_store.dart';
import 'package:koin/data/repositories/settings_repository.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  late File file;
  final key = DbKeyStore.generate();

  setUp(() {
    dir = Directory.systemTemp.createTempSync('koin_enc_');
    file = File('${dir.path}/koin_test.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> writeEncrypted() async {
    final db = KoinDatabase(
      NativeDatabase(file, setup: (raw) => KoinDatabase.applyKey(raw, key)),
    );
    await SettingsRepository(
      db,
    ).setString(SettingKeys.userName, 'secret-marker');
    await db.close();
  }

  test('the bundled SQLite is the encrypting SQLite3MultipleCiphers build', () {
    final db = sqlite3.openInMemory();
    expect(
      db.select('SELECT sqlite3mc_version() AS v').first['v'],
      isA<String>(),
    );
    db.close();
  });

  test('keys are 256-bit hex and random', () {
    expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(DbKeyStore.generate(), isNot(key));
  });

  test('the database file is encrypted', () async {
    await writeEncrypted();
    final bytes = file.readAsBytesSync();
    expect(String.fromCharCodes(bytes.take(15)), isNot('SQLite format 3'));
    expect(String.fromCharCodes(bytes).contains('secret-marker'), isFalse);
  });

  test('it opens with the right key only', () async {
    await writeEncrypted();

    final noKey = sqlite3.open(file.path);
    expect(
      () => noKey.select('SELECT * FROM settings'),
      throwsA(isA<SqliteException>()),
    );
    noKey.close();

    final wrong = sqlite3.open(file.path);
    expect(
      () => KoinDatabase.applyKey(wrong, DbKeyStore.generate()),
      throwsA(isA<SqliteException>()),
    );
    wrong.close();

    final db = KoinDatabase(
      NativeDatabase(file, setup: (raw) => KoinDatabase.applyKey(raw, key)),
    );
    expect(
      await SettingsRepository(db).getString(SettingKeys.userName),
      'secret-marker',
    );
    await db.close();
  });

  test('a malformed key is refused before reaching SQL', () {
    final db = sqlite3.openInMemory();
    expect(
      () => KoinDatabase.applyKey(db, "abc'; DROP TABLE x; --"),
      throwsArgumentError,
    );
    db.close();
  });
}
