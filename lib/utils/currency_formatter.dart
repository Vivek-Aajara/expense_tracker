import 'package:intl/intl.dart';

String formatINR(double amount, {bool showDecimals = true}) {
  final formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits:
        showDecimals ? (amount == amount.roundToDouble() ? 0 : 2) : 0,
  );
  return formatter.format(amount);
}

String formatCompactINR(double amount) {
  if (amount >= 10000000) {
    return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
  } else if (amount >= 100000) {
    return '₹${(amount / 100000).toStringAsFixed(1)}L';
  } else if (amount >= 1000) {
    return '₹${(amount / 1000).toStringAsFixed(1)}k';
  }
  return '₹${amount.toStringAsFixed(0)}';
}

String formatDateShort(DateTime date) {
  return DateFormat('dd MMM yyyy').format(date);
}

String formatDateHeader(DateTime date) {
  return DateFormat('EEEE, d MMMM yyyy').format(date);
}
