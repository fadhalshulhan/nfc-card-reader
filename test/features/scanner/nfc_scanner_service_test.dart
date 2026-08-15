import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_card_reader/core/errors/nfc_exception.dart';
import 'package:nfc_card_reader/features/scanner/data/nfc_scanner_service.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';

void main() {
  const service = NfcScannerService();

  group('error mapping', () {
    test('maps timeout', () {
      final error = service.mapPlatformError(Exception('408 timeout'));
      expect(error, isA<NfcTimeoutException>());
      expect(nfcExceptionUserTitle(error), 'Kartu tidak terdeteksi');
    });

    test('maps tag lost', () {
      final error = service.mapPlatformError(Exception('Tag was lost'));
      expect(error, isA<NfcTagLostException>());
    });

    test('maps disabled', () {
      final error = service.mapPlatformError(Exception('NFC is disabled'));
      expect(error, isA<NfcDisabledException>());
    });
  });

  group('normalizeTag', () {
    test('maps mifare classic metadata without inventing brand', () {
      final tag = NFCTag(
        NFCTagType.mifare_classic,
        '04AABBCC',
        'ISO 14443-3A',
        '0004',
        '08',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        false,
        '',
        0,
        false,
        false,
        null,
        null,
      );

      final card = service.normalizeTag(tag);
      expect(card.id, '04AABBCC');
      expect(card.technology, NfcTechnology.mifareClassic);
      expect(card.atqa, '0004');
      expect(card.sak, '08');
      expect(card.rawMetadata['type'], 'mifare_classic');
    });
  });
}
