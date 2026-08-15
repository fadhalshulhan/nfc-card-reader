import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';

/// KMT often uses FeliCa (NFC-F). NFC-F alone is NOT enough to claim KMT.
class KmtAdapter extends CardAdapter {
  @override
  String get id => 'kmt';

  @override
  CardBrand get brand => CardBrand.kmt;

  @override
  String get displayName => 'KMT';

  @override
  bool canHandle(NfcCard card) {
    final confirmed = card.rawMetadata['confirmed_brand']?.toLowerCase();
    if (confirmed == 'kmt') {
      return true;
    }
    final systemCode = (card.systemCode ?? '').toUpperCase();
    final known = card.rawMetadata['kmt_system_code']?.toUpperCase();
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
          'Kartu FeliCa/transit teridentifikasi sebagai KMT berdasarkan bukti sistem, tetapi riwayat/saldo transit tidak diekspos tanpa protokol resmi.',
    );
  }
}
