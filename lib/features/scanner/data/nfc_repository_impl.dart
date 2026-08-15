import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:nfc_card_reader/core/errors/nfc_exception.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/brizzi_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/flazz_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/jakcard_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/kmt_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/mandiri_emoney_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/tapcash_adapter.dart';
import 'package:nfc_card_reader/features/cards/data/adapters/unknown_card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/history/data/scan_history_store.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';
import 'package:nfc_card_reader/features/scanner/data/nfc_scanner_service.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/card_transaction.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';
import 'package:nfc_card_reader/features/scanner/domain/repositories/nfc_repository.dart';
import 'package:uuid/uuid.dart';

class NfcRepositoryImpl implements NfcRepository {
  NfcRepositoryImpl({
    required this._scanner,
    required this._historyStore,
    CardDetector? detector,
    List<CardAdapter>? adapters,
  }) : _adapters =
           adapters ??
           [
             BrizziAdapter(),
             MandiriEmoneyAdapter(),
             FlazzAdapter(),
             TapCashAdapter(),
             KmtAdapter(),
             JakCardAdapter(),
             UnknownCardAdapter(),
           ],
       _uuid = const Uuid() {
    _detector = detector ?? CardDetector(_adapters);
  }

  final NfcScannerService _scanner;
  final ScanHistoryStore _historyStore;
  final List<CardAdapter> _adapters;
  final Uuid _uuid;
  late final CardDetector _detector;

  NfcCard? _lastCard;
  LatestCardSnapshot? _latestSnapshot;

  LatestCardSnapshot? get latestSnapshot => _latestSnapshot;

  @override
  Future<bool> isNfcAvailable() async {
    final status = await _scanner.availability();
    return status == NFCAvailability.available;
  }

  @override
  Future<CardReadResult> scanCard() async {
    String? iosAlert;
    String? iosError;
    try {
      await _scanner.ensureAvailable();
      final card = await _scanner.pollAndNormalize();
      _lastCard = card;

      final adapter = _detector.detect(card);
      final result = await adapter.readCard(card);
      await _persistResult(result);
      iosAlert = 'Selesai membaca kartu';
      return result;
    } on NfcException catch (error) {
      iosError = error.message;
      rethrow;
    } catch (error) {
      iosError = 'Gagal membaca kartu';
      throw _scanner.mapPlatformError(error);
    } finally {
      await _scanner.finish(
        iosAlertMessage: iosAlert,
        iosErrorMessage: iosError,
      );
    }
  }

  @override
  Future<List<ScanHistoryEntry>> getHistory() {
    return _historyStore.getAll();
  }

  @override
  Future<void> clearHistory() {
    return _historyStore.clear();
  }

  @override
  Future<NfcCard?> lastScannedCard() async => _lastCard;

  Future<void> _persistResult(CardReadResult result) async {
    final entry = switch (result) {
      CardReadSuccess(
        :final brand,
        :final cardType,
        :final nfcCard,
        :final balance,
        :final cardNumber,
        :final message,
      ) =>
        (
          snapshot: LatestCardSnapshot(
            brand: brand,
            cardType: cardType,
            cardId: nfcCard.id,
            technology: CardEvidence.technologyLabel(nfcCard),
            updatedAt: balance.readAt,
            resultKind: 'success',
            cardNumber: cardNumber,
            balance: balance,
            message: message,
            nfcCard: nfcCard,
          ),
          history: ScanHistoryEntry(
            id: _uuid.v4(),
            cardId: nfcCard.id,
            cardBrand: brand.displayName,
            cardType: cardType,
            timestamp: balance.readAt,
            type: TransactionType.unknown,
            amount: 0,
            balanceAfter: balance.amount,
            source: TransactionSource.nfc,
            resultKind: 'success',
            label: 'Scan saldo berhasil',
            technology: CardEvidence.technologyLabel(nfcCard),
            message: message,
            debugDump: CardEvidence.debugDump(nfcCard),
          ),
        ),
      CardPartiallyRead(
        :final brand,
        :final cardType,
        :final nfcCard,
        :final message,
        :final reason,
        :final cardNumber,
      ) =>
        (
          snapshot: LatestCardSnapshot(
            brand: brand,
            cardType: cardType,
            cardId: nfcCard.id,
            technology: CardEvidence.technologyLabel(nfcCard),
            updatedAt: DateTime.now(),
            resultKind: 'partial',
            cardNumber: cardNumber,
            balance: null,
            message: message,
            nfcCard: nfcCard,
          ),
          history: ScanHistoryEntry(
            id: _uuid.v4(),
            cardId: nfcCard.id,
            cardBrand: brand.displayName,
            cardType: cardType,
            timestamp: DateTime.now(),
            type: TransactionType.unknown,
            amount: 0,
            source: TransactionSource.nfc,
            resultKind: 'partial',
            label: 'Kartu terdeteksi (saldo tidak tersedia)',
            technology: CardEvidence.technologyLabel(nfcCard),
            message: '$message\n$reason',
            debugDump: CardEvidence.debugDump(nfcCard),
          ),
        ),
      CardUnsupported(
        :final nfcCard,
        :final message,
        :final reason,
        :final detectedTechnology,
      ) =>
        (
          snapshot: LatestCardSnapshot(
            brand: CardBrand.unknown,
            cardType: 'Unknown NFC Card',
            cardId: nfcCard.id,
            technology: detectedTechnology,
            updatedAt: DateTime.now(),
            resultKind: 'unsupported',
            balance: null,
            message: message,
            nfcCard: nfcCard,
          ),
          history: ScanHistoryEntry(
            id: _uuid.v4(),
            cardId: nfcCard.id,
            cardBrand: CardBrand.unknown.displayName,
            cardType: 'Unknown NFC Card',
            timestamp: DateTime.now(),
            type: TransactionType.unknown,
            amount: 0,
            source: TransactionSource.nfc,
            resultKind: 'unsupported',
            label: 'Unknown NFC Card',
            technology: detectedTechnology,
            message: '$message\n$reason',
            debugDump: CardEvidence.debugDump(nfcCard),
          ),
        ),
      CardReadFailure(:final nfcCard, :final message, :final reason) => (
        snapshot: LatestCardSnapshot(
          brand: CardBrand.unknown,
          cardType: 'Read Failure',
          cardId: nfcCard?.id ?? 'unknown',
          technology: nfcCard == null
              ? 'unknown'
              : CardEvidence.technologyLabel(nfcCard),
          updatedAt: DateTime.now(),
          resultKind: 'failure',
          message: message,
          nfcCard: nfcCard,
        ),
        history: ScanHistoryEntry(
          id: _uuid.v4(),
          cardId: nfcCard?.id ?? 'unknown',
          cardBrand: CardBrand.unknown.displayName,
          cardType: 'Read Failure',
          timestamp: DateTime.now(),
          type: TransactionType.unknown,
          amount: 0,
          source: TransactionSource.nfc,
          resultKind: 'failure',
          label: 'Gagal membaca',
          technology: nfcCard == null
              ? 'unknown'
              : CardEvidence.technologyLabel(nfcCard),
          message: '$message\n$reason',
          debugDump: nfcCard == null ? null : CardEvidence.debugDump(nfcCard),
        ),
      ),
    };

    _latestSnapshot = entry.snapshot;
    await _historyStore.add(entry.history);
  }
}
