import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_card_reader/core/errors/nfc_exception.dart';
import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/history/data/scan_history_store.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';
import 'package:nfc_card_reader/features/scanner/data/nfc_repository_impl.dart';
import 'package:nfc_card_reader/features/scanner/data/nfc_scanner_service.dart';
import 'package:nfc_card_reader/features/scanner/domain/repositories/nfc_repository.dart';

final scanHistoryStoreProvider = Provider<ScanHistoryStore>((ref) {
  throw UnimplementedError('ScanHistoryStore must be overridden in main()');
});

final nfcScannerServiceProvider = Provider<NfcScannerService>((ref) {
  return const NfcScannerService();
});

final nfcRepositoryProvider = Provider<NfcRepository>((ref) {
  return NfcRepositoryImpl(
    scanner: ref.watch(nfcScannerServiceProvider),
    historyStore: ref.watch(scanHistoryStoreProvider),
  );
});

final developerModeProvider =
    StateNotifierProvider<DeveloperModeController, bool>((ref) {
      return DeveloperModeController(ref.watch(scanHistoryStoreProvider));
    });

class DeveloperModeController extends StateNotifier<bool> {
  DeveloperModeController(this._store) : super(false) {
    _load();
  }

  final ScanHistoryStore _store;

  Future<void> _load() async {
    state = await _store.getDeveloperMode();
  }

  Future<void> setEnabled(bool value) async {
    await _store.setDeveloperMode(value);
    state = value;
  }
}

enum ScanUiPhase {
  idle,
  checking,
  scanning,
  success,
  partial,
  unsupported,
  error,
  timeout,
  disabled,
  unavailable,
}

class ScanSessionState {
  const ScanSessionState({
    this.phase = ScanUiPhase.idle,
    this.result,
    this.errorTitle,
    this.errorMessage,
    this.latest,
  });

  final ScanUiPhase phase;
  final CardReadResult? result;
  final String? errorTitle;
  final String? errorMessage;
  final LatestCardSnapshot? latest;

  ScanSessionState copyWith({
    ScanUiPhase? phase,
    CardReadResult? result,
    String? errorTitle,
    String? errorMessage,
    LatestCardSnapshot? latest,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return ScanSessionState(
      phase: phase ?? this.phase,
      result: clearResult ? null : (result ?? this.result),
      errorTitle: clearError ? null : (errorTitle ?? this.errorTitle),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      latest: latest ?? this.latest,
    );
  }
}

final scanSessionProvider =
    StateNotifierProvider<ScanSessionController, ScanSessionState>((ref) {
      return ScanSessionController(ref.watch(nfcRepositoryProvider));
    });

class ScanSessionController extends StateNotifier<ScanSessionState> {
  ScanSessionController(this._repository) : super(const ScanSessionState());

  final NfcRepository _repository;
  bool _busy = false;

  Future<void> startScan() async {
    if (_busy) {
      return;
    }
    _busy = true;
    state = state.copyWith(
      phase: ScanUiPhase.scanning,
      clearError: true,
      clearResult: true,
    );

    try {
      final result = await _repository.scanCard();
      final latest = (_repository as NfcRepositoryImpl).latestSnapshot;

      final phase = switch (result) {
        CardReadSuccess() => ScanUiPhase.success,
        CardPartiallyRead() => ScanUiPhase.partial,
        CardUnsupported() => ScanUiPhase.unsupported,
        CardReadFailure() => ScanUiPhase.error,
      };

      state = state.copyWith(phase: phase, result: result, latest: latest);
    } on NfcDisabledException catch (error) {
      state = state.copyWith(
        phase: ScanUiPhase.disabled,
        errorTitle: 'NFC belum aktif',
        errorMessage: error.message,
      );
    } on NfcUnavailableException catch (error) {
      state = state.copyWith(
        phase: ScanUiPhase.unavailable,
        errorTitle: 'NFC tidak tersedia',
        errorMessage: error.message,
      );
    } on NfcTimeoutException catch (error) {
      state = state.copyWith(
        phase: ScanUiPhase.timeout,
        errorTitle: 'Kartu tidak terdeteksi',
        errorMessage: error.message,
      );
    } on NfcException catch (error) {
      state = state.copyWith(
        phase: ScanUiPhase.error,
        errorTitle: nfcExceptionUserTitle(error),
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        phase: ScanUiPhase.error,
        errorTitle: 'Kesalahan NFC',
        errorMessage: error.toString(),
      );
    } finally {
      _busy = false;
    }
  }

  void resetToIdle() {
    state = state.copyWith(phase: ScanUiPhase.idle, clearError: true);
  }
}

final historyProvider = FutureProvider<List<ScanHistoryEntry>>((ref) async {
  ref.watch(scanSessionProvider);
  return ref.watch(nfcRepositoryProvider).getHistory();
});

final latestCardProvider = Provider<LatestCardSnapshot?>((ref) {
  final session = ref.watch(scanSessionProvider);
  if (session.latest != null) {
    return session.latest;
  }
  final repo = ref.watch(nfcRepositoryProvider);
  if (repo is NfcRepositoryImpl) {
    return repo.latestSnapshot;
  }
  return null;
});
