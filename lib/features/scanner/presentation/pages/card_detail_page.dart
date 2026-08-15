import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_card_reader/core/utils/currency_utils.dart';
import 'package:nfc_card_reader/core/utils/hex_utils.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';
import 'package:nfc_card_reader/features/scanner/presentation/providers/scan_providers.dart';

class CardDetailPage extends ConsumerWidget {
  const CardDetailPage({super.key, required this.snapshot});

  final LatestCardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final developerMode = ref.watch(developerModeProvider);
    final card = snapshot.nfcCard;

    return Scaffold(
      appBar: AppBar(title: Text(snapshot.brand.displayName)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _tile('Issuer', snapshot.brand.issuerLabel),
          _tile('Tipe', snapshot.cardType),
          _tile(
            'Saldo',
            snapshot.hasReadableBalance
                ? CurrencyUtils.formatIdr(snapshot.balance!.amount)
                : 'Tidak tersedia',
          ),
          _tile(
            'Nomor / ID',
            HexUtils.formatCardNumber(
              snapshot.cardNumber ?? snapshot.cardId,
              mask: !developerMode,
            ),
          ),
          _tile('Teknologi NFC', snapshot.technology),
          _tile('Terakhir dibaca', snapshot.updatedAt.toLocal().toString()),
          if (snapshot.message != null) _tile('Status', snapshot.message!),
          const SizedBox(height: 12),
          if (!snapshot.hasReadableBalance)
            const Text(
              'Kartu berhasil terdeteksi, tetapi protokol saldo kartu ini '
              'tidak tersedia atau memerlukan akses khusus.',
            ),
          if (developerMode && card != null) ...[
            const SizedBox(height: 24),
            Text(
              'Debug Metadata',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SelectableText(CardEvidence.debugDump(card)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: CardEvidence.debugDump(card)),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Debug info disalin')),
                  );
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Debug Information'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
