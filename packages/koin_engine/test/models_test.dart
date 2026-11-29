import 'package:koin_engine/koin_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('parses SMS amount formats to paise', () {
      expect(Money.tryParse('1,25,000.50')!.minor, 12500050);
      expect(Money.tryParse('250')!.minor, 25000);
      expect(Money.tryParse('5.9')!.minor, 590);
      expect(Money.tryParse('.50')!.minor, 50);
      expect(Money.tryParse('1,000.')!.minor, 100000);
      expect(Money.tryParse('abc'), isNull);
      expect(Money.tryParse(null), isNull);
    });

    test('exact arithmetic and formatting', () {
      final total = Money.tryParse('0.10')! + Money.tryParse('0.20')!;
      expect(total.minor, 30); // no floating point drift
      expect(total.toDecimalString(), '0.30');
      expect(const Money(-1505).toDecimalString(), '-15.05');
    });

    test('refuses mixing currencies', () {
      expect(
        () => const Money(100) + const Money(100, 'USD'),
        throwsArgumentError,
      );
    });
  });

  group('enums wire values match the Python engine', () {
    test('round trip', () {
      expect(TxnType.creditCard.wire, 'CREDIT');
      expect(TxnType.fromWire('INVESTMENT'), TxnType.investment);
      expect(TxnDirection.fromWire('credit'), TxnDirection.credit);
      expect(
        RejectionReason.fromWire('future_debit'),
        RejectionReason.futureDebit,
      );
      expect(
        RejectionReason.fromWire('something_new'),
        RejectionReason.unrecognized,
      );
      expect(BillKind.fromWire('credit_card'), BillKind.creditCard);
      expect(PayeeType.fromWire(null), PayeeType.unknown);
    });
  });

  group('KoinTransaction', () {
    const t = KoinTransaction(
      txnId: 'abc123',
      direction: TxnDirection.debit,
      type: TxnType.expense,
      amount: Money(25000),
      bank: 'HDFC Bank',
      sender: 'VM-HDFCBK-S',
      smsBody: 'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY',
      smsTimestampMs: 1760000000000,
      txnDate: '2025-10-09',
      accountLast4: '1234',
      payee: 'Swiggy',
      payeeType: PayeeType.merchant,
      merchantRaw: 'SWIGGY',
      balance: Money(950000),
      category: 'Food & Drinks',
    );

    test('JSON round trip keeps every field', () {
      final back = KoinTransaction.fromJson(t.toJson());
      expect(back, t);
      expect(back.amount.minor, 25000);
      expect(back.balance!.minor, 950000);
      expect(t.toJson()['bank_name'], 'HDFC Bank');
      expect(t.toJson()['type'], 'EXPENSE');
    });

    test(
      'copyWith changes only what is given, and can clear nullable fields',
      () {
        final c = t.copyWith(
          type: TxnType.transfer,
          category: null,
          duplicateOf: 'x',
        );
        expect(c.type, TxnType.transfer);
        expect(c.category, isNull);
        expect(c.duplicateOf, 'x');
        expect(c.payee, 'Swiggy');
        expect(c.amount, t.amount);
      },
    );
  });

  test('Bill and BalanceSnapshot JSON round trip', () {
    const b = Bill(
      billId: 'b1',
      kind: BillKind.creditCard,
      biller: 'HDFC Bank Credit Card',
      amountDue: Money(250000),
      minDue: Money(12500),
      dueDate: '2025-10-20',
      accountLast4: '4455',
      sender: 'VM-HDFCBK-S',
      smsBody: 'Amount Due Rs.2500 ...',
    );
    expect(Bill.fromJson(b.toJson()), b);

    const s = BalanceSnapshot(
      bank: 'HDFC Bank',
      accountLast4: '1234',
      asOf: '2025-10-09T14:23:20',
      balance: Money(950000),
    );
    expect(BalanceSnapshot.fromJson(s.toJson()), s);
  });

  test('engine API is wired but not implemented yet (step 3)', () {
    expect(
      () => KoinEngine().parse(const Sms(body: 'x', sender: 'y')),
      throwsUnimplementedError,
    );
  });
}
