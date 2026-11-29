import 'package:flutter_test/flutter_test.dart';
import 'package:koin/data/local/models/settings_model.dart';
import 'package:koin/data/local/models/transaction_model.dart';

void main() {
  TransactionModel sample({String ref = '612345678901', DateTime? at}) =>
      TransactionModel(
        bankCode: 'HDFCBK',
        amount: 250.0,
        bankName: 'HDFC Bank',
        bankPhoto: 'assets/logos/HDFC Bank.png',
        accountLastFourDigits: '1234',
        merchantName: 'SWIGGY',
        dateTime: at ?? DateTime(2026, 10, 9, 14, 23),
        referenceNumber: ref,
        smsType: TransactionType.debit,
        messageAddress: 'VM-HDFCBK-S',
        messageBody: 'Sent Rs.250.00 From HDFC Bank A/C *1234 To SWIGGY',
        category: 'food & drinks',
      );

  group('TransactionModel', () {
    test('toMap / fromMap round-trip', () {
      final t = sample();
      final back = TransactionModel.fromMap(t.toMap());
      expect(back.amount, t.amount);
      expect(back.smsType, TransactionType.debit);
      expect(back.dateTime, t.dateTime);
      expect(back.merchantName, 'SWIGGY');
      expect(back.category, 'food & drinks');
    });

    test(
      'dedupKey: same SMS -> same key; different ref or minute -> different key',
      () {
        expect(sample().dedupKey, sample().dedupKey);
        expect(sample().dedupKey, isNot(sample(ref: '612345678902').dedupKey));
        expect(
          sample().dedupKey,
          isNot(sample(at: DateTime(2026, 10, 9, 14, 24)).dedupKey),
        );
      },
    );
  });

  group('SettingsModel', () {
    test('toMap / fromMap round-trip keeps flags and profile', () {
      final s = SettingsModel(
        onboardingCompleted: true,
        smsContactGranted: true,
        username: 'Test User',
        phoneNumber: '9876543210',
      );
      final back = SettingsModel.fromMap(s.toMap());
      expect(back.onboardingCompleted, isTrue);
      expect(back.smsContactGranted, isTrue);
      expect(back.notificationGranted, isFalse);
      expect(back.username, 'Test User');
      expect(back.phoneNumber, '9876543210');
    });
  });
}
