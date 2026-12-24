import 'package:intl/intl.dart';

final NumberFormat _moneyFormat = NumberFormat.currency(
  locale: 'en_US',
  symbol: '৳',
  decimalDigits: 0,
);

String formatMoney(num value) => _moneyFormat.format(value);

String formatShortDate(DateTime date) => DateFormat('d MMM').format(date);
String formatFullDate(DateTime date) => DateFormat('d MMM yyyy').format(date);
String formatMonth(DateTime date) => DateFormat('MMMM yyyy').format(date);
