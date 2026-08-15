import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_card_reader/core/utils/hex_utils.dart';

void main() {
  group('HexUtils', () {
    test('normalize strips non-hex and uppercases', () {
      expect(HexUtils.normalize('ab cd-ef'), 'ABCDEF');
    });

    test('bytesToHex and hexToBytes round-trip', () {
      final bytes = [0x01, 0xA2, 0xFF];
      final hex = HexUtils.bytesToHex(bytes);
      expect(hex, '01A2FF');
      expect(HexUtils.hexToBytes(hex), bytes);
    });

    test('formatUid groups and can mask', () {
      expect(HexUtils.formatUid('6013500700540967'), '6013 5007 0054 0967');
      expect(
        HexUtils.formatUid('6013500700540967', mask: true),
        '6013 **** **** 0967',
      );
    });

    test('formatCardNumber masks by default', () {
      expect(
        HexUtils.formatCardNumber('6013500700540967'),
        '6013 **** **** 0967',
      );
    });
  });
}
