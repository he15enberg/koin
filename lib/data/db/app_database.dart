import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import 'daos/accounts_dao.dart';
import 'daos/bills_dao.dart';
import 'daos/merchant_rules_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/sms_log_dao.dart';
import 'daos/transactions_dao.dart';
import 'tables/other_tables.dart';
import 'tables/transactions_table.dart';

part 'app_database.g.dart';

/// Koin's encrypted on-device database (drift on SQLite3MultipleCiphers).
///
/// Money columns are always `*_minor` integers (paise). Everything here is derived from SMS except the
/// user-owned columns, merchant rules and settings.
@DriftDatabase(
  tables: [
    Transactions,
    SmsLog,
    Accounts,
    BalanceSnapshots,
    Bills,
    MerchantRules,
    Settings,
  ],
  daos: [
    TransactionsDao,
    SmsLogDao,
    AccountsDao,
    BillsDao,
    MerchantRulesDao,
    SettingsDao,
  ],
)
class KoinDatabase extends _$KoinDatabase {
  KoinDatabase(super.executor);

  /// Opens the encrypted database file. [hexKey] is a 64-char hex string (256-bit key) from [DbKeyStore].
  /// The UI and the background SMS handler share one connection across isolates.
  factory KoinDatabase.open({required String hexKey}) {
    assert(_hex64.hasMatch(hexKey), 'hexKey must be 64 hex characters');
    return KoinDatabase(
      driftDatabase(
        name: fileName,
        native: DriftNativeOptions(
          shareAcrossIsolates: true,
          databasePath: () async => (await file()).path,
          setup: (db) => applyKey(db, hexKey),
        ),
      ),
    );
  }

  /// The database file (app-private storage).
  static Future<File> file() async => File(
    p.join((await getApplicationSupportDirectory()).path, '$fileName.sqlite'),
  );

  static const fileName = 'koin_v2';
  static final _hex64 = RegExp(r'^[0-9a-f]{64}$');

  /// Unlocks an encrypted SQLite connection. Must run before any other statement.
  /// Throws if the key is wrong (the first read fails with "file is not a database").
  static void applyKey(CommonDatabase db, String hexKey) {
    if (!_hex64.hasMatch(hexKey)) {
      throw ArgumentError('hexKey must be 64 lower-case hex characters');
    }
    db.execute("PRAGMA hexkey = '$hexKey';");
    db.select('SELECT count(*) FROM sqlite_master;');
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );
}
