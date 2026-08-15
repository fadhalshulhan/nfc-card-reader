import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';

class UnknownCardAdapter extends CardAdapter {
  @override
  String get id => 'unknown';

  @override
  CardBrand get brand => CardBrand.unknown;

  @override
  String get displayName => 'Unknown NFC Card';

  @override
  bool canHandle(NfcCard card) => true;

  @override
  double confidence(NfcCard card) => 0.01;

  @override
  Future<CardReadResult> readCard(NfcCard card) async {
    final tech = CardEvidence.technologyLabel(card);
    final isLikelyEmoneyShell = CardEvidence.looksLikeMifareClassic(card);

    return CardUnsupported(
      detectedTechnology: tech,
      nfcCard: card,
      reason: isLikelyEmoneyShell
          ? 'Tag MIFARE/ISO 14443 terdeteksi. Banyak kartu e-money Indonesia memakai teknologi ini, tetapi merek tidak dapat diklaim hanya dari UID/teknologi, dan saldo memerlukan kunci proprietary.'
          : 'Tidak ada bukti protokol yang cukup untuk mengidentifikasi merek kartu atau membaca saldo.',
      message:
          'Unknown NFC Card. Metadata NFC ditampilkan untuk debugging dan pengembangan adapter di masa depan.',
    );
  }
}
