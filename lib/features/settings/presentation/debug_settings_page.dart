import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/scanner/presentation/providers/scan_providers.dart';

class DebugSettingsPage extends ConsumerWidget {
  const DebugSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(developerModeProvider);
    final latest = ref.watch(latestCardProvider);
    final history = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Developer / Debug Mode'),
            subtitle: const Text(
              'Tampilkan metadata NFC lengkap secara lokal. Tidak mengirim data ke server.',
            ),
            value: enabled,
            onChanged: (value) {
              ref.read(developerModeProvider.notifier).setEnabled(value);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Platform NFC notes'),
            subtitle: const Text(
              'Android: NFC-A/B/F/V, MIFARE Classic sector ops (device-dependent).\n'
              'iOS: Core NFC session; MIFARE Classic sector auth/read limited vs Android.\n'
              'Saldo e-money bank Indonesia biasanya butuh kunci proprietary — tidak diimplementasikan.',
            ),
          ),
          ListTile(
            title: const Text('Hapus riwayat scan lokal'),
            onTap: () async {
              await ref.read(nfcRepositoryProvider).clearHistory();
              ref.invalidate(historyProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Riwayat dihapus')),
                );
              }
            },
          ),
          if (enabled && latest?.nfcCard != null) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last card debug',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  SelectableText(CardEvidence.debugDump(latest!.nfcCard!)),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(
                          text: CardEvidence.debugDump(latest.nfcCard!),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy Debug Information'),
                  ),
                ],
              ),
            ),
          ],
          history.when(
            data: (entries) =>
                ListTile(title: Text('${entries.length} entri riwayat lokal')),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
