import 'package:flutter/material.dart';
import 'package:nfc_card_reader/app/theme/app_theme.dart';
import 'package:nfc_card_reader/core/utils/hex_utils.dart';
import 'package:nfc_card_reader/features/cards/domain/card_adapter.dart';
import 'package:nfc_card_reader/features/cards/domain/card_detector.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';
import 'package:nfc_card_reader/core/utils/currency_utils.dart';

class NfcCardView extends StatelessWidget {
  const NfcCardView({super.key, required this.result});

  final CardReadResult result;

  @override
  Widget build(BuildContext context) {
    return switch (result) {
      CardReadSuccess(
        :final brand,
        :final cardType,
        :final nfcCard,
        :final balance,
        :final cardNumber,
        :final message,
      ) =>
        _ResultShell(
          title: brand.displayName,
          subtitle: brand.issuerLabel,
          accent: AppTheme.successGreen,
          children: [
            _kv('Tipe Kartu', cardType),
            _kv('Saldo', CurrencyUtils.formatIdr(balance.amount)),
            _kv(
              'Nomor / ID',
              HexUtils.formatCardNumber(cardNumber ?? nfcCard.id, mask: false),
            ),
            _kv('Teknologi', CardEvidence.technologyLabel(nfcCard)),
            _kv('Diperbarui', balance.readAt.toLocal().toString()),
            const SizedBox(height: 8),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      CardPartiallyRead(
        :final brand,
        :final cardType,
        :final nfcCard,
        :final message,
        :final reason,
        :final cardNumber,
      ) =>
        _ResultShell(
          title: 'Kartu Terdeteksi',
          subtitle: brand.displayName,
          accent: AppTheme.warningAmber,
          children: [
            _kv('Tipe Kartu', cardType),
            _kv('Teknologi', CardEvidence.technologyLabel(nfcCard)),
            _kv('Card ID', HexUtils.formatUid(cardNumber ?? nfcCard.id)),
            _kv('Status', 'Informasi saldo tidak dapat dibaca.'),
            const SizedBox(height: 8),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(reason, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      CardUnsupported(
        :final nfcCard,
        :final detectedTechnology,
        :final message,
        :final reason,
      ) =>
        _ResultShell(
          title: 'Unknown NFC Card',
          subtitle: detectedTechnology,
          accent: AppTheme.primaryBlue,
          children: [
            _kv('NFC Technology', detectedTechnology),
            _kv('Card ID', HexUtils.formatUid(nfcCard.id)),
            _kv('Manufacturer', nfcCard.manufacturer ?? '—'),
            _kv('System Code', nfcCard.systemCode ?? '—'),
            _kv('ATQA', nfcCard.atqa ?? '—'),
            _kv('SAK', nfcCard.sak ?? '—'),
            _kv('NDEF', nfcCard.ndefAvailable?.toString() ?? '—'),
            const SizedBox(height: 8),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(reason, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      CardReadFailure(:final message, :final reason, :final nfcCard) =>
        _ResultShell(
          title: 'Gagal membaca',
          subtitle: nfcCard == null ? 'NFC' : HexUtils.formatUid(nfcCard.id),
          accent: AppTheme.dangerRed,
          children: [
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(reason, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
    };
  }

  Widget _kv(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              key,
              style: const TextStyle(color: AppTheme.subtleText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultShell extends StatelessWidget {
  const _ResultShell({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.children,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
