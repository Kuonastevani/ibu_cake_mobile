import 'package:flutter/services.dart';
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

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  static String formatDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final buf = StringBuffer();
    for (int i = 0; i < normalized.length; i++) {
      final posFromRight = normalized.length - i;
      if (i > 0 && posFromRight % 3 == 0) {
        buf.write('.');
      }
      buf.write(normalized[i]);
    }
    return buf.toString();
  }

  static double parseValue(String formatted) {
    final clean = formatted.replaceAll('.', '').replaceAll(',', '').trim();
    return double.tryParse(clean) ?? 0;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatDigits(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
