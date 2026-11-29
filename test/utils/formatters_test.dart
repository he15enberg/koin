import 'package:flutter_test/flutter_test.dart';
import 'package:koin/core/bank_brands.dart';
import 'package:koin/core/categories.dart';
import 'package:koin/utils/formatters/formatters.dart';

void main() {
  group('money (paise)', () {
    test('uses Indian digit grouping and no decimals', () {
      expect(Formatters.money(123456700), '₹12,34,567');
      expect(Formatters.money(0), '₹0');
      expect(Formatters.money(25050), '₹251'); // rounded
    });
    test('exact shows paise only when there are any', () {
      expect(Formatters.money(25050, exact: true), '₹250.50');
      expect(Formatters.money(25000, exact: true), '₹250');
    });
  });

  group('shortMoney', () {
    test('short labels for charts', () {
      expect(Formatters.shortMoney(95000), '950');
      expect(Formatters.shortMoney(150000), '1.5k');
      expect(Formatters.shortMoney(25000000), '2.5L');
    });
  });

  group('formatDateTimeToLongString', () {
    test('weekday, ordinal day, month and 12-hour time', () {
      // 25 Nov 2026 is a Wednesday
      expect(
        Formatters.formatDateTimeToLongString(DateTime(2026, 11, 25, 13, 51)),
        'Wed, 25th Nov, 1:51 pm',
      );
      // Monday and Sunday edges (was off by one before)
      expect(
        Formatters.formatDateTimeToLongString(DateTime(2026, 11, 23, 0, 5)),
        'Mon, 23rd Nov, 12:05 am',
      );
      expect(
        Formatters.formatDateTimeToLongString(DateTime(2026, 11, 29, 12)),
        'Sun, 29th Nov, 12:00 pm',
      );
    });

    test('11th-13th use "th"', () {
      expect(
        Formatters.formatDateTimeToLongString(DateTime(2026, 11, 12, 9)),
        startsWith('Thu, 12th Nov'),
      );
    });
  });

  group('formatToShortDate', () {
    test('today shows the time, other days show day and month', () {
      final now = DateTime.now();
      expect(
        Formatters.formatToShortDate(
          DateTime(now.year, now.month, now.day, 9, 5),
        ),
        'Today, 09:05',
      );
      expect(Formatters.formatToShortDate(DateTime(2025, 3, 7)), '7 Mar');
    });
  });

  group('AppCategories', () {
    test('all 25 engine categories are registered', () {
      expect(AppCategories.debit.length + AppCategories.credit.length, 25);
      expect(AppCategories.of('Food & Drinks').name, 'Food & Drinks');
      expect(AppCategories.of('Salary', isDebit: false).countsAsIncome, isTrue);
    });
    test('unknown names fall back to Other', () {
      expect(AppCategories.of('no-such-category'), AppCategories.unknown);
      expect(AppCategories.of(null), AppCategories.unknown);
    });
  });

  test('bank brands resolve engine names and aliases', () {
    expect(BankBrands.of('HDFC Bank'), isNotNull);
    expect(BankBrands.of('Kotak Bank'), isNotNull); // alias
    expect(BankBrands.of('Some New Bank'), isNull);
  });
}
