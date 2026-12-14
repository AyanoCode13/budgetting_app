import 'package:intl/intl.dart';

String formatMoney(
  double amount, {
  required String currencyCode,
  String? locale,
}) {
  return NumberFormat.simpleCurrency(
    name: currencyCode,
    locale: locale,
  ).format(amount);
}
