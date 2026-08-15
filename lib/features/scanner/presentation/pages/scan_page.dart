import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_card_reader/app/theme/app_theme.dart';
import 'package:nfc_card_reader/features/scanner/presentation/pages/card_detail_page.dart';
import 'package:nfc_card_reader/features/scanner/presentation/providers/scan_providers.dart';
import 'package:nfc_card_reader/features/scanner/presentation/widgets/nfc_card_view.dart';
import 'package:nfc_card_reader/features/scanner/presentation/widgets/nfc_scan_button.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scanSessionProvider.notifier).startScan();
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(scanSessionProvider);
    final isScanning =
        session.phase == ScanUiPhase.scanning ||
        session.phase == ScanUiPhase.checking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tempelkan Kartu'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(scanSessionProvider.notifier).resetToIdle();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: isScanning
                      ? _ScanningVisual(animation: _pulse)
                      : _StatusVisual(session: session),
                ),
              ),
              if (session.result != null) ...[
                NfcCardView(result: session.result!),
                const SizedBox(height: 16),
              ],
              if (!isScanning) ...[
                NfcScanButton(
                  label: 'Scan Lagi',
                  onPressed: () {
                    ref.read(scanSessionProvider.notifier).startScan();
                  },
                ),
                const SizedBox(height: 12),
                if (session.latest != null)
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              CardDetailPage(snapshot: session.latest!),
                        ),
                      );
                    },
                    child: const Text('Lihat Detail'),
                  ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    ref.read(scanSessionProvider.notifier).resetToIdle();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Kembali'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanningVisual extends StatelessWidget {
  const _ScanningVisual({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = 0.92 + (animation.value * 0.08);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                  border: Border.all(
                    color: AppTheme.primaryBlue.withValues(
                      alpha: 0.25 + animation.value * 0.35,
                    ),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.nfc_rounded,
                  size: 72,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Tempelkan kartu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Letakkan kartu NFC di bagian belakang HP',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Menunggu kartu...',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppTheme.primaryBlue),
            ),
          ],
        );
      },
    );
  }
}

class _StatusVisual extends StatelessWidget {
  const _StatusVisual({required this.session});

  final ScanSessionState session;

  @override
  Widget build(BuildContext context) {
    final (icon, title, subtitle, color) = switch (session.phase) {
      ScanUiPhase.success => (
        Icons.check_circle_outline,
        'Berhasil',
        session.errorMessage ?? 'Saldo berhasil dibaca dari kartu',
        AppTheme.successGreen,
      ),
      ScanUiPhase.partial => (
        Icons.info_outline,
        'Kartu Terdeteksi',
        'Informasi saldo tidak dapat dibaca.',
        AppTheme.warningAmber,
      ),
      ScanUiPhase.unsupported => (
        Icons.help_outline,
        'Unknown NFC Card',
        'Kartu terdeteksi, tetapi saldo belum dapat dibaca.',
        AppTheme.primaryBlue,
      ),
      ScanUiPhase.disabled => (
        Icons.nfc,
        session.errorTitle ?? 'NFC belum aktif',
        session.errorMessage ??
            'Aktifkan NFC di pengaturan perangkat untuk membaca kartu.',
        AppTheme.warningAmber,
      ),
      ScanUiPhase.unavailable => (
        Icons.phonelink_off,
        session.errorTitle ?? 'NFC tidak tersedia',
        session.errorMessage ?? 'Perangkat ini tidak mendukung NFC.',
        AppTheme.dangerRed,
      ),
      ScanUiPhase.timeout => (
        Icons.timer_off_outlined,
        session.errorTitle ?? 'Kartu tidak terdeteksi',
        session.errorMessage ??
            'Pastikan kartu ditempelkan di bagian belakang HP.',
        AppTheme.warningAmber,
      ),
      _ => (
        Icons.error_outline,
        session.errorTitle ?? 'Gagal',
        session.errorMessage ?? 'Terjadi kesalahan saat membaca NFC.',
        AppTheme.dangerRed,
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 72, color: color),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
