import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _php = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 2,
  );

  static final DateFormat _date = DateFormat('MMM d, y');
  static final DateFormat _dateShort = DateFormat('MMM d');
  static final DateFormat _dateTime = DateFormat('MMM d, y • h:mm a');

  static String php(num value) => _php.format(value);
  static String date(DateTime value) => _date.format(value);
  static String dateShort(DateTime value) => _dateShort.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);

  static String qty(num value) =>
      NumberFormat.decimalPattern('en_PH').format(value);
}

