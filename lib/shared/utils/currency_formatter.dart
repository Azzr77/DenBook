import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _numberFormat = NumberFormat('#,##0.00');

  static String format(
    double amount, {
    String symbol = 'KSh',
  }) {
    return '$symbol ${_numberFormat.format(amount)}';
  }
}