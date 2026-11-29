import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/other_tables.dart';

part 'settings_dao.g.dart';

/// Raw key-value settings (values are JSON strings). Use SettingsRepository for typed access.
@DriftAccessor(tables: [Settings])
class SettingsDao extends DatabaseAccessor<KoinDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.attachedDatabase);

  Future<String?> read(String key) async => (await (select(
    settings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watch(String key) => (select(
    settings,
  )..where((s) => s.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  Future<void> write(String key, String value) => into(
    settings,
  ).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<int> remove(String key) =>
      (delete(settings)..where((s) => s.key.equals(key))).go();
}
