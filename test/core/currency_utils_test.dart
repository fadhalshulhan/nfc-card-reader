import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_card_reader/core/utils/currency_utils.dart';

void main() {
  group('CurrencyUtils', () {
    test('formats IDR without decimals', () {
      expect(CurrencyUtils.formatIdr(20000), contains('20.000'));
      expect(CurrencyUtils.formatIdr(20000), startsWith('Rp'));
    });

    test('nullable shows unavailable', () {
      expect(CurrencyUtils.formatIdrNullable(null), 'Tidak tersedia');
    });

    test('parseIdr extracts digits', () {
      expect(CurrencyUtils.parseIdr('Rp 20.000'), 20000);
      expect(CurrencyUtils.parseIdr(null), isNull);
    });
  });
}
