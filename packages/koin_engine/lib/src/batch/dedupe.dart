/// Port of `dedupe.py` and `accounts.py`: batch dedupe, self-transfer linking, account-bank fix, balance snapshots.
///
/// Gates, in order:
///  1. identical SMS (same sender core + body + timestamp)            -> drop
///  2. IOB double SMS ("SB-" with 6-digit ref + full-ref payee SMS)     -> merge into one
///  3. same full reference + amount + direction                         -> duplicate
///  4. same content (amount|type|merchant|ref) within 5 min, same balance -> duplicate
///  5. card-bill payment acknowledged twice ("received" + "credited")   -> duplicate
/// Self-transfers between the user's own accounts are linked (type TRANSFER), not dropped.
library;

import '../models/balance_snapshot.dart';
import '../models/enums.dart';
import '../models/money.dart';
import '../models/results.dart';
import '../models/transaction.dart';
import '../text/py.dart';
import '../text/text.dart';

const _windowS = 5 * 60;
const _pairWindowS = 10 * 60;
const _cardPayWindowS = 3 * 24 * 3600;

final _cardPay = RegExp(
  r'\bpayment of\b.{0,40}?\b(?:(received) towards your credit card|(?:was |has been )?(credited) to your (?:credit )?card)',
  caseSensitive: false,
);

/// Mutable holder so merges and TRANSFER typing are visible through every list that references it
/// (the Python version mutates objects in place).
class _W {
  _W(this.t);
  KoinTransaction t;
}

String? _cardPaymentKind(KoinTransaction t) {
  if (t.type != TxnType.income) return null;
  final m = _cardPay.firstMatch(t.smsBody);
  return m == null ? null : (m.group(1) ?? m.group(2))!.toLowerCase();
}

double _ts(KoinTransaction t) {
  if (t.smsTimestampMs != 0) return t.smsTimestampMs / 1000;
  final d = t.txnDate;
  if (d == null || d.isEmpty) return 0;
  final p = DateTime.tryParse(d);
  if (p == null) return 0;
  final asUtc = DateTime.utc(
    p.year,
    p.month,
    p.day,
    p.hour,
    p.minute,
    p.second,
  );
  return asUtc.subtract(ist).millisecondsSinceEpoch /
      1000; // naive date-times are IST
}

String _contentKey(KoinTransaction t) {
  final payee = (t.merchantRaw ?? '').isNotEmpty
      ? t.merchantRaw!
      : (t.vpa ?? '');
  return '${t.amount.minor}|${t.type.wire}|${payee.toLowerCase()}|${(t.reference ?? '').toLowerCase()}';
}

String _dir(KoinTransaction t) => t.type == TxnType.income ? 'in' : 'out';

bool _empty(Object? v) => v == null || v == '';

/// Fills empty fields of [primary] from [extra] (balance, available, account, merchant, vpa, channel).
void _mergeInto(_W primary, KoinTransaction extra) {
  final p = primary.t;
  primary.t = p.copyWith(
    balance: p.balance ?? extra.balance,
    available: p.available ?? extra.available,
    accountLast4: _empty(p.accountLast4) && !_empty(extra.accountLast4)
        ? extra.accountLast4
        : p.accountLast4,
    merchantRaw: _empty(p.merchantRaw) && !_empty(extra.merchantRaw)
        ? extra.merchantRaw
        : p.merchantRaw,
    vpa: _empty(p.vpa) && !_empty(extra.vpa) ? extra.vpa : p.vpa,
    channel: _empty(p.channel) && !_empty(extra.channel)
        ? extra.channel
        : p.channel,
  );
}

const upiAppSenders = {
  'SBIUPI',
}; // sender cores that report linked accounts of any bank

/// Re-attributes UPI-app SMS to the account's real bank (SBI UPI SMS about an HDFC account -> HDFC).
List<KoinTransaction> resolveAccountBanks(List<KoinTransaction> txns) {
  final own = <String, Set<String>>{};
  for (final t in txns) {
    if (!_empty(t.accountLast4) &&
        !upiAppSenders.contains(senderParts(t.sender).$1)) {
      own.putIfAbsent(t.accountLast4!, () => <String>{}).add(t.bank);
    }
  }
  return [
    for (final t in txns)
      if (!_empty(t.accountLast4) &&
          upiAppSenders.contains(senderParts(t.sender).$1) &&
          (own[t.accountLast4] ?? const <String>{}).length == 1 &&
          !own[t.accountLast4]!.contains(t.bank))
        t.copyWith(reportedBank: t.bank, bank: own[t.accountLast4]!.first)
      else
        t,
  ];
}

/// Port of `dedupe()` + `link_self_transfers()`.
ReconcileResult dedupe(
  List<KoinTransaction> input, {
  Set<String> ownNames = const {},
}) {
  final txns = stableSorted(
    input.map(_W.new),
    (a, b) => _ts(a.t).compareTo(_ts(b.t)),
  );
  final kept = <_W>[];
  final dups = <(_W, DuplicateReason)>[];
  final seenExact = <String, _W>{};
  final byRef = <String, _W>{};
  final byHash = <String, _W>{};
  final iobFull = <String, List<_W>>{};
  final cardPay = <String, List<(_W, String, List<bool>)>>{};

  void drop(_W w, DuplicateReason why, _W into) {
    w.t = w.t.copyWith(duplicateOf: into.t.txnId);
    dups.add((w, why));
  }

  for (final w in txns) {
    final t = w.t;
    final exact =
        '${senderParts(t.sender).$1}\u0000${t.smsBody}\u0000${t.smsTimestampMs}';
    final prevExact = seenExact[exact];
    if (prevExact != null) {
      drop(w, DuplicateReason.identicalSms, prevExact);
      continue;
    }
    seenExact[exact] = w;
    final ts = _ts(t);

    // IOB double SMS (either order)
    if (t.refPartial && !_empty(t.reference)) {
      _W? match;
      for (final p in iobFull[t.reference] ?? const <_W>[]) {
        if (p.t.amount == t.amount &&
            _dir(p.t) == _dir(t) &&
            (_ts(p.t) - ts).abs() <= _pairWindowS) {
          match = p;
          break;
        }
      }
      if (match != null) {
        _mergeInto(match, t);
        drop(w, DuplicateReason.iobPair, match);
        continue;
      }
    }
    if (!_empty(t.reference) &&
        !t.refPartial &&
        t.bank == 'Indian Overseas Bank') {
      _W? partner;
      for (final p in kept) {
        if (p.t.refPartial &&
            p.t.reference == slice(t.reference!, 0, 6) &&
            p.t.amount == t.amount &&
            _dir(p.t) == _dir(t) &&
            (_ts(p.t) - ts).abs() <= _pairWindowS) {
          partner = p;
          break;
        }
      }
      if (partner != null) {
        kept.remove(partner);
        _mergeInto(w, partner.t);
        drop(partner, DuplicateReason.iobPair, w);
      }
    }

    // same full reference
    final cur = w.t;
    if (!_empty(cur.reference) &&
        !cur.refPartial &&
        cur.reference!.length >= 8) {
      final k =
          '${cur.reference!.toLowerCase()}|${cur.amount.minor}|${_dir(cur)}';
      final prev = byRef[k];
      if (prev != null) {
        _mergeInto(prev, cur);
        drop(w, DuplicateReason.sameReference, prev);
        continue;
      }
    }

    // content in window (different balances => two real transactions)
    final h = _contentKey(cur);
    final prev = byHash[h];
    if (prev != null) {
      final p = prev.t;
      bool differs(Money? a, Money? b) => a != null && b != null && a != b;
      final diffBalance =
          differs(p.balance, cur.balance) ||
          differs(p.available, cur.available);
      if ((_ts(p) - ts).abs() <= _windowS &&
          p.smsBody != cur.smsBody &&
          !diffBalance) {
        drop(w, DuplicateReason.sameContentInWindow, prev);
        continue;
      }
    }

    // card-bill payment acknowledged twice
    final kind = _cardPaymentKind(cur);
    if (kind != null) {
      final ck =
          '${cur.accountLast4}|${cur.amount.minor}|${slice(cur.txnDate ?? '', 0, 10)}';
      (_W, String, List<bool>)? slot;
      for (final s in cardPay[ck] ?? const <(_W, String, List<bool>)>[]) {
        if (!s.$3[0] &&
            s.$2 != kind &&
            (_ts(s.$1.t) - ts).abs() <= _cardPayWindowS) {
          slot = s;
          break;
        }
      }
      if (slot != null) {
        slot.$3[0] = true;
        _mergeInto(slot.$1, cur);
        drop(w, DuplicateReason.cardPaymentPair, slot.$1);
        continue;
      }
      cardPay.putIfAbsent(ck, () => []).add((w, kind, [false]));
    }

    kept.add(w);
    byHash[h] = w;
    if (!_empty(cur.reference) &&
        !cur.refPartial &&
        cur.reference!.length >= 8) {
      byRef['${cur.reference!.toLowerCase()}|${cur.amount.minor}|${_dir(cur)}'] =
          w;
      if (cur.bank == 'Indian Overseas Bank') {
        iobFull.putIfAbsent(slice(cur.reference!, 0, 6), () => []).add(w);
      }
    }
  }

  final pairs = _linkSelfTransfers(kept, ownNames);
  return ReconcileResult(
    kept: [for (final w in kept) w.t],
    duplicates: [for (final d in dups) Duplicate(d.$1.t, d.$2)],
    selfTransfers: [for (final p in pairs) (p.$1.t, p.$2.t)],
  );
}

/// Pairs an outflow from one own account with an inflow to another own account (same ref, or same amount within
/// 10 min plus an own-account / own-name hint), typing both TRANSFER.
List<(_W, _W)> _linkSelfTransfers(List<_W> txns, Set<String> ownNames) {
  final ownAccts = {
    for (final w in txns)
      if (!_empty(w.t.accountLast4) && w.t.accountLast4!.length >= 3)
        w.t.accountLast4,
  };
  final names = {for (final n in ownNames) n.toLowerCase()};
  final outs = [
    for (final w in txns)
      if (w.t.type == TxnType.expense || w.t.type == TxnType.transfer) w,
  ];
  final ins = [
    for (final w in txns)
      if (w.t.type == TxnType.income) w,
  ];
  final used = <_W>{};
  final pairs = <(_W, _W)>[];
  for (final o in outs) {
    final ot = o.t;
    final toOwn =
        (!_empty(ot.toAccount) && ownAccts.contains(lastN(ot.toAccount!, 4))) ||
        (!_empty(ot.merchantRaw) &&
            names.contains(ot.merchantRaw!.toLowerCase()));
    for (final i in ins) {
      final it = i.t;
      if (used.contains(i) ||
          it.amount != ot.amount ||
          it.accountLast4 == ot.accountLast4) {
        continue;
      }
      final sameRef =
          !_empty(ot.reference) &&
          !_empty(it.reference) &&
          lastN(ot.reference!, 12) == lastN(it.reference!, 12);
      final close = (_ts(it) - _ts(ot)).abs() <= _pairWindowS;
      final nameInVpa =
          !_empty(it.vpa) &&
          names.isNotEmpty &&
          names.any((n) => it.vpa!.toLowerCase().contains(pySplit(n).first));
      if (sameRef || (close && (toOwn || nameInVpa))) {
        o.t = o.t.copyWith(type: TxnType.transfer);
        i.t = i.t.copyWith(type: TxnType.transfer);
        used.add(i);
        pairs.add((o, i));
        break;
      }
    }
  }
  return pairs;
}

/// Every balance the transactions reported, oldest first (port of `balance_snapshots()`).
List<BalanceSnapshot> balanceSnapshots(
  List<KoinTransaction> txns, [
  List<BalanceSnapshot> extra = const [],
]) {
  final snaps = [
    for (final t in txns)
      if (t.balance != null || t.available != null || t.creditLimit != null)
        BalanceSnapshot(
          bank: t.bank,
          accountLast4: t.accountLast4,
          asOf: msToIso(t.smsTimestampMs) ?? t.txnDate,
          balance: t.balance,
          available: t.available,
          creditLimit: t.creditLimit,
          smsId: t.smsId,
          txnId: t.txnId,
        ),
    ...extra,
  ];
  return stableSorted(snaps, (a, b) => (a.asOf ?? '').compareTo(b.asOf ?? ''));
}
