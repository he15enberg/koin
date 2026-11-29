import 'package:drift/drift.dart';

/// One row per real transaction (duplicates are never stored here; see SmsLog).
///
/// Engine-owned columns are overwritten on re-import; user-owned columns (categoryUser, notes, tags, excluded,
/// lat/lng) are never touched by ingestion.
@TableIndex(name: 'idx_txn_at', columns: {#txnAt})
@TableIndex(name: 'idx_txn_direction_at', columns: {#direction, #txnAt})
@TableIndex(name: 'idx_txn_category', columns: {#category})
@TableIndex(name: 'idx_txn_account', columns: {#bank, #accountLast4})
@TableIndex(name: 'idx_txn_payee_key', columns: {#payeeKey})
@DataClassName('TxnRow')
class Transactions extends Table {
  // --- identity
  TextColumn get txnId => text()();
  TextColumn get smsKey => text().nullable()();

  // --- engine-owned
  TextColumn get direction => text()(); // TxnDirection.wire: debit | credit
  TextColumn get type =>
      text()(); // TxnType.wire: EXPENSE | INCOME | CREDIT | TRANSFER | INVESTMENT
  IntColumn get amountMinor => integer()(); // paise
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  TextColumn get bank => text()();
  TextColumn get reportedBank => text().nullable()();
  TextColumn get accountLast4 => text().nullable()();
  TextColumn get toAccount => text().nullable()();
  TextColumn get payee => text().nullable()();
  TextColumn get payeeKey =>
      text().nullable()(); // normalised payee/vpa; joins MerchantRules
  TextColumn get payeeType => text().withDefault(const Constant('unknown'))();
  TextColumn get merchantRaw => text().nullable()();
  TextColumn get vpa => text().nullable()();
  TextColumn get reference => text().nullable()();
  BoolColumn get refPartial => boolean().withDefault(const Constant(false))();
  IntColumn get balanceMinor => integer().nullable()();
  IntColumn get availableMinor => integer().nullable()();
  IntColumn get creditLimitMinor => integer().nullable()();
  TextColumn get channel => text().nullable()();
  BoolColumn get isFromCard => boolean().withDefault(const Constant(false))();
  TextColumn get txnDate => text().nullable()(); // ISO, IST
  IntColumn get txnAt =>
      integer()(); // epoch ms of txnDate (IST), for sorting and ranges
  TextColumn get dateSource => text().withDefault(const Constant('body'))();
  TextColumn get category => text().nullable()(); // engine default
  RealColumn get confidence => real().withDefault(const Constant(1.0))();
  TextColumn get template => text().nullable()();
  TextColumn get sender => text()();
  TextColumn get smsBody => text()();
  IntColumn get smsTimestampMs => integer().withDefault(const Constant(0))();

  // --- user-owned
  TextColumn get categoryUser => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get tags =>
      text().withDefault(const Constant('[]'))(); // JSON array of strings
  BoolColumn get excluded => boolean().withDefault(
    const Constant(false),
  )(); // excluded from spend totals
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();

  // --- bookkeeping
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {txnId};
}
