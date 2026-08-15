import 'package:intl/intl.dart';

class CurrencyUtils {
  const CurrencyUtils._();

  static final NumberFormat _idr = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String formatIdr(int amount) => _idr.format(amount);

  static String formatIdrNullable(int? amount) {
    if (amount == null) {
      return 'Tidak tersedia';
    }
    return formatIdr(amount);
  }

  static int? parseIdr(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final digits = raw.replaceAll(RegExp(r'[^\d-]'), '');
    if (digits.isEmpty || digits == '-') {
      return null;
    }
    return int.tryParse(digits);
  }
}
