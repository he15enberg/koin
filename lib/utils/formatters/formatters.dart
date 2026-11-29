import 'package:intl/intl.dart';

class Formatters {
  static final _rupees = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final _rupeesPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Paise -> "₹1,25,000". Paise are shown only when [exact] is true and the amount has any.
  static String money(int minor, {bool exact = false}) {
    if (exact && minor % 100 != 0) return _rupeesPaise.format(minor / 100);
    return _rupees.format((minor / 100).round());
  }

  static String formatToShortDate(DateTime date) {
    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;

    if (isToday) {
      final timeFormat = DateFormat('HH:mm');
      return 'Today, ${timeFormat.format(date)}';
    } else {
      final formatter = DateFormat('d MMM');
      return formatter.format(date);
    }
  }

  static String formatDateTimeToLongString(DateTime dateTime) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday =
        weekdays[dateTime.weekday - 1]; // DateTime.weekday: 1 = Mon … 7 = Sun
    final month = months[dateTime.month - 1];
    final day = dateTime.day;

    String suffix;
    if (day >= 11 && day <= 13) {
      suffix = 'th';
    } else {
      switch (day % 10) {
        case 1:
          suffix = 'st';
          break;
        case 2:
          suffix = 'nd';
          break;
        case 3:
          suffix = 'rd';
          break;
        default:
          suffix = 'th';
      }
    }

    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final ampm = dateTime.hour >= 12 ? 'pm' : 'am';

    return '$weekday, $day$suffix $month, $hour:$minute $ampm';
  }

  /// Short chart labels from paise: 950 -> "950", 1500 -> "1.5k", 250000 -> "2.5L".
  static String shortMoney(int minor) {
    final amount = minor / 100;
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}k';
    return amount.toStringAsFixed(0);
  }
}
