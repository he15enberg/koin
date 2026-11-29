import 'package:flutter_test/flutter_test.dart';
import 'package:koin/utils/formatters/formatters.dart';

void main() {
  group('formatToRupees', () {
    test('uses Indian digit grouping and no decimals', () {
      expect(Formatters.formatToRupees(1234567), '₹12,34,567');
      expect(Formatters.formatToRupees(0), '₹0');
    });
  });

  group('formatAmountToKRupees', () {
    test('short labels for charts', () {
      expect(Formatters.formatAmountToKRupees(950), '950');
      expect(Formatters.formatAmountToKRupees(1500), '1.5k');
      expect(Formatters.formatAmountToKRupees(250000), '2.5L');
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

  test('getCategoryInfo falls back for unknown categories', () {
    expect(Formatters.getCategoryInfo('food & drinks')['icon'], isNotNull);
    expect(Formatters.getCategoryInfo('no-such-category')['icon'], isNotNull);
  });
}
