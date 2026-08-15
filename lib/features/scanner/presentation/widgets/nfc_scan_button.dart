import 'package:flutter/material.dart';
import 'package:nfc_card_reader/app/theme/app_theme.dart';

class NfcScanButton extends StatelessWidget {
  const NfcScanButton({
    super.key,
    required this.onPressed,
    this.label = 'Scan Kartu',
    this.outlined = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.nfc_rounded),
        label: Text(label),
      );
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.nfc_rounded),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
    );
  }
}
