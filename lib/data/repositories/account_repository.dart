import '../db/app_database.dart';

/// Accounts / cards found in SMS, with their latest balance.
class AccountRepository {
  AccountRepository(this._db);

  final KoinDatabase _db;

  Stream<List<AccountRow>> watchAll({bool includeHidden = false}) =>
      _db.accountsDao.watchAll(includeHidden: includeHidden);

  Stream<List<BalanceSnapshotRow>> watchHistory(String bank, String last4) =>
      _db.accountsDao.watchHistory(bank, last4);

  Future<void> rename(int id, String? name) => _db.accountsDao.rename(
    id,
    (name == null || name.trim().isEmpty) ? null : name.trim(),
  );

  Future<void> setHidden(int id, {required bool hidden}) =>
      _db.accountsDao.setHidden(id, hidden: hidden);
}
