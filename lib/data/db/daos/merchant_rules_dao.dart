import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/other_tables.dart';

part 'merchant_rules_dao.g.dart';

/// "Always categorise this payee as X" rules created from user corrections.
@DriftAccessor(tables: [MerchantRules])
class MerchantRulesDao extends DatabaseAccessor<KoinDatabase>
    with _$MerchantRulesDaoMixin {
  MerchantRulesDao(super.attachedDatabase);

  Future<void> put(String payeeKey, String category) =>
      into(merchantRules).insertOnConflictUpdate(
        MerchantRulesCompanion.insert(
          payeeKey: payeeKey,
          category: category,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

  Future<int> remove(String payeeKey) =>
      (delete(merchantRules)..where((r) => r.payeeKey.equals(payeeKey))).go();

  /// payeeKey -> category; fed to the engine's categoriser as the learned map.
  Future<Map<String, String>> asMap() async => {
    for (final r in await select(merchantRules).get()) r.payeeKey: r.category,
  };

  Stream<List<MerchantRuleRow>> watchAll() => (select(
    merchantRules,
  )..orderBy([(r) => OrderingTerm.asc(r.payeeKey)])).watch();
}
