import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _numberFormat = NumberFormat.decimalPattern('id_ID');

  static String rupiah(num amount) => _rupiahFormat.format(amount);

  static String rupiahCompact(num amount) {
    if (amount >= 1000000) {
      final jt = amount / 1000000;
      return 'Rp ${jt.toStringAsFixed(jt.truncateToDouble() == jt ? 0 : 2)}jt';
    }
    return rupiah(amount);
  }

  static String number(num value) => _numberFormat.format(value);

  static String dateFull(DateTime date) =>
      DateFormat('d MMMM yyyy', 'id_ID').format(date);

  static String dateShort(DateTime date) =>
      DateFormat('dd MMM yyyy', 'id_ID').format(date);

  static String timeWib(DateTime date) =>
      '${DateFormat('HH:mm', 'id_ID').format(date)} WIB';

  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy', 'id_ID').format(date);
}
