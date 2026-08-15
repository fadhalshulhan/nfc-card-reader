import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/card_transaction.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';
import 'package:nfc_card_reader/features/scanner/domain/repositories/nfc_repository.dart';

/// Fake repository for unit tests only — production uses real NFC hardware.
class FakeNfcRepository implements NfcRepository {
  FakeNfcRepository({this.result, this.history = const []});

  final CardReadResult? result;
  final List<ScanHistoryEntry> history;
  var scanCalls = 0;

  @override
  Future<void> clearHistory() async {}

  @override
  Future<List<ScanHistoryEntry>> getHistory() async => history;

  @override
  Future<bool> isNfcAvailable() async => true;

  @override
  Future<NfcCard?> lastScannedCard() async => null;

  @override
  Future<CardReadResult> scanCard() async {
    scanCalls += 1;
    return result ??
        CardUnsupported(
          detectedTechnology: 'ISO 14443-3A',
          nfcCard: const NfcCard(
            id: 'TEST',
            type: 'unknown',
            standard: 'ISO 14443-3A',
            technology: NfcTechnology.unknown,
          ),
          reason: 'fake',
        );
  }
}

void main() {
  test('FakeNfcRepository records scan calls', () async {
    final repo = FakeNfcRepository();
    await repo.scanCard();
    expect(repo.scanCalls, 1);
    expect(await repo.isNfcAvailable(), isTrue);
  });

  test('ScanHistoryEntry json round-trip', () {
    final entry = ScanHistoryEntry(
      id: '1',
      cardId: 'AA',
      cardBrand: 'Unknown NFC Card',
      cardType: 'Unknown NFC Card',
      timestamp: DateTime.utc(2026, 1, 1),
      type: TransactionType.unknown,
      amount: 0,
      source: TransactionSource.nfc,
      resultKind: 'unsupported',
    );
    final restored = ScanHistoryEntry.fromJson(entry.toJson());
    expect(restored.cardId, 'AA');
    expect(restored.source, TransactionSource.nfc);
  });
}
