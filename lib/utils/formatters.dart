import 'package:intl/intl.dart';

final NumberFormat _rupeeFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

final DateFormat _shortDateFormat = DateFormat('d MMM', 'en_IN');

String formatRupees(num amount) => _rupeeFormat.format(amount);

String formatShortDate(DateTime date) =>
    _shortDateFormat.format(date.toLocal());
