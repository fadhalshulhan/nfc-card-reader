import 'package:flutter/material.dart';
import 'package:nfc_card_reader/app/theme/app_theme.dart';
import 'package:nfc_card_reader/features/scanner/presentation/pages/home_page.dart';

class NfcCardReaderApp extends StatelessWidget {
  const NfcCardReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NFC Card Reader',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const HomePage(),
    );
  }
}
