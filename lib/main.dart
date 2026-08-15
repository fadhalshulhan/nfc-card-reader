import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nfc_card_reader/app/app.dart';
import 'package:nfc_card_reader/features/history/data/scan_history_store.dart';
import 'package:nfc_card_reader/features/scanner/presentation/providers/scan_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await Hive.initFlutter();

  final historyStore = ScanHistoryStore();
  await historyStore.init();

  runApp(
    ProviderScope(
      overrides: [scanHistoryStoreProvider.overrideWithValue(historyStore)],
      child: const NfcCardReaderApp(),
    ),
  );
}
