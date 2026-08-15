import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nfc_card_reader/app/theme/app_theme.dart';
import 'package:nfc_card_reader/core/utils/currency_utils.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';

class TransactionItem extends StatelessWidget {
  const TransactionItem({super.key, required this.entry});

  final ScanHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat(
      'd MMM yyyy, HH.mm',
      'id_ID',
    ).format(entry.timestamp);
    final isSuccess = entry.resultKind == 'success';
    final icon = switch (entry.resultKind) {
      'success' => Icons.account_balance_wallet_outlined,
      'partial' => Icons.info_outline_rounded,
      'unsupported' => Icons.help_outline_rounded,
      _ => Icons.error_outline_rounded,
    };
    final amountLabel = isSuccess && entry.balanceAfter != null
        ? CurrencyUtils.formatIdr(entry.balanceAfter!)
        : entry.label ?? entry.cardType;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.softBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.cardBrand,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(date, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Flexible(
            child: Text(
              amountLabel,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isSuccess ? AppTheme.successGreen : AppTheme.subtleText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyHistoryHint extends StatelessWidget {
  const EmptyHistoryHint({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Riwayat transaksi tidak tersedia untuk kartu ini.\n'
        'Riwayat scan lokal akan muncul setelah Anda memindai kartu NFC.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
