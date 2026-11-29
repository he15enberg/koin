import '../models/balance_snapshot.dart';
import '../models/results.dart';
import '../models/sms.dart';
import '../models/transaction.dart';

/// The Koin SMS engine. Stateless and pure: no I/O, no database, no Flutter.
///
/// ```dart
/// final engine = KoinEngine();
/// final r = engine.parse(Sms(body: body, sender: 'VM-HDFCBK-S', timestampMs: ts));
/// if (r.isTransaction) save(r.transaction!);
/// ```
class KoinEngine {
  KoinEngine();

  /// Parses one SMS into a transaction, or a rejection (optionally carrying a bill or balance snapshot).
  ParseResult parse(Sms sms) =>
      throw UnimplementedError('ported in step 3 (engine.py)');

  /// Dedupes [incoming] against itself and against [existing] (already stored, e.g. the last 7 days),
  /// fixes account banks for UPI-app SMS, and links self-transfers between own accounts.
  ReconcileResult reconcile(
    List<KoinTransaction> incoming, {
    List<KoinTransaction> existing = const [],
    Set<String> ownNames = const {},
  }) => throw UnimplementedError('ported in step 3 (dedupe.py, accounts.py)');

  /// Category for a transaction: user rules > learned payee map > keywords > defaults.
  String categorize(
    KoinTransaction t, {
    List<UserRule> rules = const [],
    Map<String, String> learned = const {},
  }) => throw UnimplementedError('ported in step 3 (categorize.py)');

  /// Every balance the transactions reported, oldest first.
  List<BalanceSnapshot> balances(List<KoinTransaction> txns) =>
      throw UnimplementedError('ported in step 3 (accounts.py)');
}
