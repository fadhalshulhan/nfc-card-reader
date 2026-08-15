import 'package:nfc_card_reader/core/errors/app_exception.dart';

sealed class NfcException extends AppException {
  const NfcException(super.message, {super.code});
}

final class NfcUnavailableException extends NfcException {
  const NfcUnavailableException([
    super.message = 'Perangkat ini tidak mendukung NFC.',
  ]) : super(code: 'nfc_unavailable');
}

final class NfcDisabledException extends NfcException {
  const NfcDisabledException([
    super.message = 'NFC belum aktif. Aktifkan NFC di pengaturan perangkat.',
  ]) : super(code: 'nfc_disabled');
}

final class NfcTimeoutException extends NfcException {
  const NfcTimeoutException([
    super.message =
        'Kartu tidak terdeteksi. Pastikan kartu ditempelkan di bagian belakang HP.',
  ]) : super(code: 'nfc_timeout');
}

final class NfcTagLostException extends NfcException {
  const NfcTagLostException([
    super.message =
        'Kartu terlepas saat dibaca. Tempelkan kembali dan coba lagi.',
  ]) : super(code: 'nfc_tag_lost');
}

final class NfcUnsupportedException extends NfcException {
  const NfcUnsupportedException([
    super.message =
        'Kartu terdeteksi, tetapi operasi ini tidak didukung di perangkat/platform ini.',
  ]) : super(code: 'nfc_unsupported');
}

final class NfcPermissionException extends NfcException {
  const NfcPermissionException([
    super.message = 'Izin NFC tidak tersedia untuk aplikasi ini.',
  ]) : super(code: 'nfc_permission');
}

final class NfcReadException extends NfcException {
  const NfcReadException([super.message = 'Gagal membaca data dari kartu NFC.'])
    : super(code: 'nfc_read');
}

String nfcExceptionUserMessage(Object error) {
  if (error is NfcException) {
    return error.message;
  }
  return 'Terjadi kesalahan saat membaca NFC.';
}

String nfcExceptionUserTitle(Object error) {
  return switch (error) {
    NfcUnavailableException() => 'NFC tidak tersedia',
    NfcDisabledException() => 'NFC belum aktif',
    NfcTimeoutException() => 'Kartu tidak terdeteksi',
    NfcTagLostException() => 'Kartu terlepas',
    NfcUnsupportedException() => 'Kartu belum didukung',
    NfcPermissionException() => 'Izin NFC diperlukan',
    NfcReadException() => 'Gagal membaca kartu',
    _ => 'Kesalahan NFC',
  };
}
