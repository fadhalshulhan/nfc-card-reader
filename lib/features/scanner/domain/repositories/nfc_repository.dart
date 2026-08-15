import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';

abstract class NfcRepository {
  Future<bool> isNfcAvailable();
  Future<CardReadResult> scanCard();
  Future<List<ScanHistoryEntry>> getHistory();
  Future<void> clearHistory();
  Future<NfcCard?> lastScannedCard();
}
