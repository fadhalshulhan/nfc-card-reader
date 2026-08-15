import 'package:flutter/material.dart';
import 'package:nfc_card_reader/app/theme/app_theme.dart';
import 'package:nfc_card_reader/core/utils/currency_utils.dart';
import 'package:nfc_card_reader/core/utils/hex_utils.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.snapshot, this.onTap});

  final LatestCardSnapshot snapshot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasBalance = snapshot.hasReadableBalance;
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryBlue,
                AppTheme.accentBlue.withValues(alpha: 0.92),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      snapshot.brand.issuerLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      snapshot.brand.displayName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Saldo',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasBalance
                      ? CurrencyUtils.formatIdr(snapshot.balance!.amount)
                      : 'Tidak tersedia',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  HexUtils.formatCardNumber(
                    snapshot.cardNumber ?? snapshot.cardId,
                    mask: true,
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.95),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.technology,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
