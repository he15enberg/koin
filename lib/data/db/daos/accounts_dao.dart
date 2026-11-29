import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/other_tables.dart';

part 'accounts_dao.g.dart';

/// Accounts / cards and their balance history.
@DriftAccessor(tables: [Accounts, BalanceSnapshots])
class AccountsDao extends DatabaseAccessor<KoinDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.attachedDatabase);

  /// Creates the account if it's new. Never touches user fields (displayName, kind, hidden).
  Future<void> ensure(String bank, String last4, {String kind = 'savings'}) =>
      into(accounts).insert(
        AccountsCompanion.insert(
          bank: bank,
          accountLast4: last4,
          kind: Value(kind),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// Stores snapshots (one per SMS; repeats are ignored) and moves each account's latest balance forward.
  /// ISO timestamps in IST compare correctly as strings.
  Future<void> addSnapshots(List<BalanceSnapshotsCompanion> rows) =>
      transaction(() async {
        await batch(
          (b) => b.insertAll(
            balanceSnapshots,
            rows,
            mode: InsertMode.insertOrIgnore,
          ),
        );
        for (final s in rows) {
          final last4 = s.accountLast4.value;
          if (last4 == null) continue;
          final bank = s.bank.value;
          await ensure(
            bank,
            last4,
            kind: s.creditLimitMinor.value != null ? 'card' : 'savings',
          );
          final asOf = s.asOf.value;
          await (update(accounts)..where(
                (a) =>
                    a.bank.equals(bank) &
                    a.accountLast4.equals(last4) &
                    (a.balanceAsOf.isNull() |
                        (asOf == null
                            ? const Constant(false)
                            : a.balanceAsOf.isSmallerOrEqualValue(asOf))),
              ))
              .write(
                AccountsCompanion(
                  latestBalanceMinor: s.balanceMinor,
                  latestAvailableMinor: s.availableMinor,
                  latestCreditLimitMinor: s.creditLimitMinor,
                  balanceAsOf: Value(asOf),
                ),
              );
        }
      });

  Stream<List<AccountRow>> watchAll({bool includeHidden = false}) {
    final q = select(accounts)
      ..orderBy([
        (a) => OrderingTerm.asc(a.bank),
        (a) => OrderingTerm.asc(a.accountLast4),
      ]);
    if (!includeHidden) q.where((a) => a.hidden.equals(false));
    return q.watch();
  }

  Future<int> rename(int id, String? name) =>
      (update(accounts)..where((a) => a.id.equals(id))).write(
        AccountsCompanion(displayName: Value(name)),
      );

  Future<int> setHidden(int id, {required bool hidden}) =>
      (update(accounts)..where((a) => a.id.equals(id))).write(
        AccountsCompanion(hidden: Value(hidden)),
      );

  Stream<List<BalanceSnapshotRow>> watchHistory(String bank, String last4) =>
      (select(balanceSnapshots)
            ..where((s) => s.bank.equals(bank) & s.accountLast4.equals(last4))
            ..orderBy([(s) => OrderingTerm.asc(s.asOf)]))
          .watch();
}
