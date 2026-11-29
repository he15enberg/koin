import 'package:drift/drift.dart';

/// Every bank SMS seen, parsed or not. Lets re-scans skip work and powers "report missed SMS".
@TableIndex(name: 'idx_sms_status', columns: {#status})
@DataClassName('SmsLogRow')
class SmsLog extends Table {
  TextColumn get smsKey => text()();
  TextColumn get sender => text()();
  TextColumn get body => text()();
  IntColumn get timestampMs => integer()();

  /// txn | duplicate | rejected | bill | balance | error
  TextColumn get status => text()();

  /// Rejection reason (wire name) or duplicate reason.
  TextColumn get reason => text().nullable()();

  /// The transaction this SMS produced, or the kept transaction it duplicated.
  TextColumn get txnId => text().nullable()();
  IntColumn get processedAt => integer()();

  /// inbox | live. A live SMS carries the SMS-centre time, the inbox copy the receive time, so the same SMS
  /// gets two keys; ingestion pairs them up ("echo") so it is never counted twice.
  TextColumn get origin => text().withDefault(const Constant('inbox'))();

  @override
  Set<Column> get primaryKey => {smsKey};
}

/// Bank account / card, identified by bank + last 4 digits.
@DataClassName('AccountRow')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get bank => text()();
  TextColumn get accountLast4 => text()();
  TextColumn get displayName => text().nullable()();

  /// savings | card | wallet | cash
  TextColumn get kind => text().withDefault(const Constant('savings'))();
  IntColumn get latestBalanceMinor => integer().nullable()();
  IntColumn get latestAvailableMinor => integer().nullable()();
  IntColumn get latestCreditLimitMinor => integer().nullable()();
  TextColumn get balanceAsOf => text().nullable()(); // ISO, IST
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {bank, accountLast4},
  ];
}

/// Balance history reported by SMS.
@TableIndex(name: 'idx_balance_account', columns: {#bank, #accountLast4, #asOf})
@DataClassName('BalanceSnapshotRow')
class BalanceSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get bank => text()();
  TextColumn get accountLast4 => text().nullable()();
  TextColumn get asOf => text().nullable()();
  IntColumn get balanceMinor => integer().nullable()();
  IntColumn get availableMinor => integer().nullable()();
  IntColumn get creditLimitMinor => integer().nullable()();

  /// transaction | balance_sms
  TextColumn get source => text()();
  TextColumn get txnId => text().nullable()();
  TextColumn get smsKey => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {smsKey},
  ];
}

/// Bill / due reminders read from SMS.
@TableIndex(name: 'idx_bill_due', columns: {#dueDate, #status})
@DataClassName('BillRow')
class Bills extends Table {
  TextColumn get billId => text()();
  TextColumn get kind => text()(); // BillKind.wire
  TextColumn get biller => text()();
  IntColumn get amountDueMinor => integer()();
  IntColumn get minDueMinor => integer().nullable()();
  TextColumn get dueDate => text().nullable()(); // yyyy-MM-dd
  TextColumn get accountLast4 => text().nullable()();

  /// due | paid | dismissed (user-owned once set)
  TextColumn get status => text().withDefault(const Constant('due'))();
  TextColumn get smsKey => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {billId};
}

/// User corrections: normalised payee key -> category. Applied to past and future transactions.
@DataClassName('MerchantRuleRow')
class MerchantRules extends Table {
  TextColumn get payeeKey => text()();
  TextColumn get category => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {payeeKey};
}

/// Key-value settings (values are JSON).
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
