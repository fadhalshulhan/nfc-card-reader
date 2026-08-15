import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/brizzi_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/unknown_card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';

NfcCard sampleCard({
  String id = 'AABBCCD D',
  NfcTechnology technology = NfcTechnology.mifareClassic,
  String type = 'mifare_classic',
  String standard = 'ISO 14443-3A',
  Map<String, String> raw = const {},
}) {
  return NfcCard(
    id: id.replaceAll(' ', ''),
    type: type,
    standard: standard,
    technology: technology,
    rawMetadata: raw,
  );
}

void main() {
  group('CardDetector', () {
    final adapters = [BrizziAdapter(), UnknownCardAdapter()];
    final detector = CardDetector(adapters);

    test('does not claim BRIZZI from MIFARE alone', () {
      final card = sampleCard();
      final selected = detector.detect(card);
      expect(selected.id, 'unknown');
    });

    test('selects BRIZZI only with confirmed brand evidence', () {
      final card = sampleCard(raw: const {'confirmed_brand': 'brizzi'});
      final selected = detector.detect(card);
      expect(selected.id, 'brizzi');
    });

    test('unknown adapter always can handle', () {
      expect(UnknownCardAdapter().canHandle(sampleCard()), isTrue);
    });
  });

  group('CardAdapter results', () {
    test('unknown returns unsupported without fake balance', () async {
      final result = await UnknownCardAdapter().readCard(sampleCard());
      expect(result, isA<CardUnsupported>());
      final unsupported = result as CardUnsupported;
      expect(unsupported.nfcCard.id, isNotEmpty);
    });

    test('brizzi returns partial without inventing balance', () async {
      final card = sampleCard(raw: const {'confirmed_brand': 'brizzi'});
      final result = await BrizziAdapter().readCard(card);
      expect(result, isA<CardPartiallyRead>());
      final partial = result as CardPartiallyRead;
      expect(partial.balance, isNull);
    });
  });

  group('NfcCard normalization helpers', () {
    test('technology label prefers standard', () {
      final card = sampleCard(standard: 'ISO 14443-3A');
      expect(CardEvidence.technologyLabel(card), 'ISO 14443-3A');
    });

    test('looksLikeMifareClassic', () {
      expect(CardEvidence.looksLikeMifareClassic(sampleCard()), isTrue);
      expect(
        CardEvidence.looksLikeFelica(
          sampleCard(
            technology: NfcTechnology.nfcF,
            type: 'iso18092',
            standard: 'ISO 18092',
          ),
        ),
        isTrue,
      );
    });
  });
}
