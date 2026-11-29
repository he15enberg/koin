// Readable behaviour tests, one group per area. Exhaustive parity with the Python engine is in test/golden/.
import 'package:koin_engine/koin_engine.dart';
import 'package:test/test.dart';

const t0 = 1760000000000; // 2025-10-09 IST

void main() {
  final engine = KoinEngine();
  KoinTransaction? txn(String body, String sender, [int ts = t0]) => engine
      .parse(Sms(body: body, sender: sender, timestampMs: ts))
      .transaction;

  group('bank templates (exact formats)', () {
    test('HDFC UPI sent: every field read with certainty', () {
      final t = txn(
        'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY LIMITED On 09/10/25 Ref 612345678901 '
            'Not You? Call 18002586161/SMS BLOCK UPI to 7308080808',
        'VM-HDFCBK-S',
      )!;
      expect(t.template, 'HDFC_UPI_SENT');
      expect(t.confidence, 1.0);
      expect(t.direction, TxnDirection.debit);
      expect(t.amount, const Money(25000));
      expect(t.accountLast4, '1234');
      expect(t.reference, '612345678901');
      expect(t.payee, 'Swiggy');
      expect(t.txnDate, '2025-10-09');
    });

    test('IOB "SB-" SMS keeps the balance and the 6-digit partial ref', () {
      final t = txn(
        'Rs.2750.00 Debited to SB-xxx4455 AcBal:8.25 CLRBal: 8.25 [UPI/612300 ] TEST BRANCH on 09-10-2025 10:39:03.IOB.',
        'VM-IOBCHN-S',
      )!;
      expect(
        (t.reference, t.refPartial, t.balance),
        ('612300', true, const Money(825)),
      );
    });
  });

  group('non-transactions are rejected with a reason', () {
    final cases = {
      'otp': (
        '123456 is your OTP for txn of Rs.500 at Amazon. Do not share.',
        'VM-HDFCBK-S',
      ),
      'failed': (
        'Your payment of Rs.750.00 to HILLSIDE DINER has failed. Ref 600000000008',
        'AX-ICICIB-S',
      ),
      'future_debit': (
        'Rs 499 will be debited from your A/c XX1234 on 10-10-25 for NETFLIX mandate.',
        'VM-AXISBK-S',
      ),
      'collect_request': (
        'PRIYA has requested money from you on Google Pay. Rs 300',
        'VM-SBIUPI-S',
      ),
      'promotional_sender': (
        'Get flat Rs.500 cashback on your first UPI payment!',
        'VM-HDFCBK-P',
      ),
    };
    for (final e in cases.entries) {
      test(e.key, () {
        final r = engine.parse(
          Sms(body: e.value.$1, sender: e.value.$2, timestampMs: t0),
        );
        expect(r.isTransaction, isFalse);
        expect(r.rejection!.reason.wire, e.key);
      });
    }

    test('a reversal credit is real money in, not a failure', () {
      final t = txn(
        'HDFC Bank : Your UPI transaction of 2500.00 has been reversed in your account due to technical problem (UPI Ref no. 612300000005)',
        'VM-HDFCBK-S',
      )!;
      expect(t.direction, TxnDirection.credit);
    });
  });

  group('generic extractor (any bank)', () {
    test('balance is never read as the amount', () {
      final t = txn(
        'INR 500 debited from A/c XX1234 on 09-10-25 to VPA shop@okaxis. Avl Bal Rs.12,345.00',
        'VM-KOTAKB-S',
      )!;
      expect(t.amount, const Money(50000));
      expect(t.balance, const Money(1234500));
      expect(t.template, 'GENERIC');
      expect(t.confidence, lessThan(1.0));
    });

    test(
      'foreign-currency card spend keeps its currency; limit kept apart from balance',
      () {
        final t = txn(
          'USD 11.80 spent using ICICI Bank Card XX9012 on 09-Oct-25 on EXAMPLE SAAS. Avl Limit: INR 1,95,899.53',
          'VM-ICICIT-S',
        )!;
        expect(t.amount, const Money(1180, 'USD'));
        expect(t.type, TxnType.creditCard);
        expect(t.creditLimit!.minor, 19589953);
      },
    );
  });

  group('bills and balances', () {
    test('a bill-due SMS is not a transaction but carries a Bill', () {
      final r = engine.parse(
        const Sms(
          body:
              'Amount Due Rs.2500 on HDFC Bank Credit Card 4455. Pay instantly by 20/OCT/2025 via PayZapp',
          sender: 'VM-HDFCBK-S',
          timestampMs: t0,
        ),
      );
      expect(r.rejection!.reason, RejectionReason.reminderDue);
      expect(
        (r.bill!.kind, r.bill!.amountDue, r.bill!.dueDate),
        (BillKind.creditCard, const Money(250000), '2025-10-20'),
      );
    });

    test('a balance-only SMS carries a BalanceSnapshot', () {
      final r = engine.parse(
        const Sms(
          body:
              'Dear Customer, the available balance in your A/c XX1234 is Rs.9,000.00 as on 10-10-25.',
          sender: 'VM-KOTAKB-S',
          timestampMs: t0,
        ),
      );
      expect(r.balance!.balance, const Money(900000));
    });
  });

  group('reconcile', () {
    test('IOB double SMS merge into one transaction with ref and balance', () {
      final a = txn(
        'Rs.2750.00 Debited to SB-xxx4455 AcBal:8.25 CLRBal: 8.25 [UPI/612300 ] TEST BRANCH on 09-10-2025 10:39:03.IOB.',
        'VM-IOBCHN-S',
      )!;
      final b = txn(
        'Your a/c XXXXX55 debited for payee TEST SHOP for Rs. 2750.00 on 2025-10-09, ref 612300000001.If not you, report to your bank immediately-IOB.',
        'VA-IOBCHN-S',
        t0 + 20000,
      )!;
      final rec = engine.reconcile([a, b]);
      expect(rec.kept, hasLength(1));
      expect(rec.kept.single.reference, '612300000001');
      expect(rec.kept.single.balance, const Money(825));
      expect(
        rec.duplicates.single.transaction.duplicateOf,
        rec.kept.single.txnId,
      );
    });

    test('same amount with different balances is two transactions', () {
      final a = txn(
        'Withdrawn Rs.5000 From HDFC Bank Card x9876 At TEST ATM CITY L On 2025-10-09:11:06:30 Bal Rs.8000.00 Not You? Call 18002586161',
        'VM-HDFCBK-S',
      )!;
      final b = txn(
        'Withdrawn Rs.5000 From HDFC Bank Card x9876 At TEST ATM CITY L On 2025-10-09:11:07:30 Bal Rs.3000.00 Not You? Call 18002586161',
        'VM-HDFCBK-S',
        t0 + 60000,
      )!;
      expect(engine.reconcile([a, b]).kept, hasLength(2));
    });

    test('existing transactions take part (live SMS against stored history)', () {
      final stored = txn(
        'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY On 09/10/25 Ref 612345678901 Not You? Call 18002586161',
        'VM-HDFCBK-S',
      )!;
      final again = txn(
        'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY On 09/10/25 Ref 612345678901 Not You? Call 18002586161',
        'AD-HDFCBK-T',
        t0 + 1000,
      )!;
      final rec = engine.reconcile([again], existing: [stored]);
      expect(rec.kept.single.txnId, stored.txnId);
      expect(rec.duplicates.single.reason, DuplicateReason.sameReference);
    });
  });

  group('categorize', () {
    test('keywords, longest wins, user override', () {
      final swiggy = txn(
        'Sent Rs.450.00 From HDFC Bank A/C *1234 To SWIGGY INSTAMART On 09/10/25 Ref 612345678902 Not You?',
        'VM-HDFCBK-S',
      )!;
      expect(engine.categorize(swiggy), 'Groceries');
      expect(
        engine.categorize(
          swiggy,
          learned: {'swiggy instamart': 'Food & Drinks'},
        ),
        'Food & Drinks',
      );
    });

    test('debit and credit lists never cross', () {
      final salary = txn(
        'Update! INR 50,000.00 deposited in HDFC Bank A/c XX1234 on 09-OCT-25 for A2AINT01-TEST CORP PRIVATE LIMITED-Salary-Salary Oct 25.'
            'Avl bal INR 50,016.88. Cheque deposits in A/C are subject to clearing',
        'VM-HDFCBK-S',
      )!;
      expect(engine.categorize(salary), 'Salary');
    });
  });

  test('txn id is stable across re-scans and DLT prefixes', () {
    const body =
        'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY On 09/10/25 Ref 612345678901';
    expect(txn(body, 'VM-HDFCBK-S')!.txnId, txn(body, 'AD-HDFCBK-T')!.txnId);
  });
}
