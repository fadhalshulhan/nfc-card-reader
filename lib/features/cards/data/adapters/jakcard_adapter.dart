import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';

class JakCardAdapter extends CardAdapter {
  @override
  String get id => 'jakcard';

  @override
  CardBrand get brand => CardBrand.jakCard;

  @override
  String get displayName => 'JakCard';

  @override
  bool canHandle(NfcCard card) {
    final confirmed = card.rawMetadata['confirmed_brand']?.toLowerCase();
    if (confirmed == 'jakcard' || confirmed == 'jaklingko') {
      return true;
    }
    final systemCode = (card.systemCode ?? '').toUpperCase();
    final known = card.rawMetadata['jakcard_system_code']?.toUpperCase();
    return known != null &&
        known.isNotEmpty &&
        systemCode.isNotEmpty &&
        systemCode == known;
  }

  @override
  double confidence(NfcCard card) {
    if (!canHandle(card)) {
      return 0;
    }
    return CardEvidence.looksLikeFelica(card) ? 0.85 : 0.6;
  }

  @override
  Future<CardReadResult> readCard(NfcCard card) async {
    return CardPartiallyRead(
      cardType: displayName,
      brand: brand,
      nfcCard: card,
      reason:
          'JakCard terdeteksi dari bukti protokol yang tersedia, tetapi saldo tidak dapat dibaca tanpa akses issuer.',
    );
  }
}
