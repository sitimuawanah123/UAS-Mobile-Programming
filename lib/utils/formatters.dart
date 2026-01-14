import 'package:intl/intl.dart';

class AppFormatters {
  static String toRupiah(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }
}

String formatRupiah(num val) => AppFormatters.toRupiah(val);
