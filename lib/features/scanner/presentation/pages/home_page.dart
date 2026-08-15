import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_card_reader/features/scanner/presentation/pages/card_detail_page.dart';
import 'package:nfc_card_reader/features/scanner/presentation/pages/scan_page.dart';
import 'package:nfc_card_reader/features/scanner/presentation/providers/scan_providers.dart';
import 'package:nfc_card_reader/features/scanner/presentation/widgets/balance_card.dart';
import 'package:nfc_card_reader/features/scanner/presentation/widgets/nfc_scan_button.dart';
import 'package:nfc_card_reader/features/scanner/presentation/widgets/transaction_item.dart';
import 'package:nfc_card_reader/features/settings/presentation/debug_settings_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(latestCardProvider);
    final historyAsync = ref.watch(historyProvider);
    final developerMode = ref.watch(developerModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Saldo'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan / Debug',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DebugSettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(historyProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              if (latest == null)
                _EmptyHero(onScan: () => _openScan(context))
              else
                BalanceCard(
                  snapshot: latest,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CardDetailPage(snapshot: latest),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 16),
              NfcScanButton(
                label: latest == null ? 'Scan Kartu' : 'Scan Kartu Lain',
                outlined: latest != null,
                onPressed: () => _openScan(context),
              ),
              const SizedBox(height: 28),
              Text(
                'Riwayat Transaksi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              historyAsync.when(
                data: (entries) {
                  if (entries.isEmpty) {
                    return const EmptyHistoryHint();
                  }
                  final visible = developerMode
                      ? entries
                      : entries.take(20).toList();
                  return Column(
                    children: [
                      for (final entry in visible)
                        TransactionItem(entry: entry),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Text('Gagal memuat riwayat: $error'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openScan(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ScanPage()));
  }
}

class _EmptyHero extends StatelessWidget {
  const _EmptyHero({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.credit_card_rounded,
            size: 48,
            color: Color(0xFF1B4F9C),
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada kartu',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Tempelkan kartu NFC fisik ke belakang HP untuk membaca metadata. '
            'Saldo hanya ditampilkan jika protokol kartu memungkinkan.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextButton(onPressed: onScan, child: const Text('Mulai Scan')),
        ],
      ),
    );
  }
}
