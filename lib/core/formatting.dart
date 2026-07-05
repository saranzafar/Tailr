import 'package:intl/intl.dart';

String formatMoney(double v) {
  final hasCents = v != v.roundToDouble();
  final f = NumberFormat(hasCents ? '#,##0.00' : '#,##0', 'en');
  return 'Rs. ${f.format(v)}';
}

String formatDate(DateTime d, String localeName) =>
    DateFormat.yMMMd(localeName).format(d);
