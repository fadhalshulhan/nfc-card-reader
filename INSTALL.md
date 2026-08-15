# Cara Install & Coba di HP

Repo publik: https://github.com/fadhalshulhan/nfc-card-reader

NFC **hanya bekerja di HP fisik** yang punya chip NFC. Emulator / simulator biasanya tidak cukup.

---

## Android — paling mudah (APK)

### Opsi A: Download dari GitHub Releases (disarankan)

1. Buka: https://github.com/fadhalshulhan/nfc-card-reader/releases
2. Unduh APK sesuai chip HP:
   - kebanyakan HP modern: `app-arm64-v8a-release.apk`
   - HP lama 32-bit: `app-armeabi-v7a-release.apk`
3. Di HP: **Settings → Security** → izinkan install dari browser/Files
4. Buka file APK → Install
5. Aktifkan **NFC** di pengaturan HP
6. Buka app → **Scan Kartu** → tempel kartu di belakang HP

> Catatan: APK ini di-sign dengan **debug/release key lokal**, bukan Play Store. Android bisa menampilkan peringatan “unknown source” — itu normal untuk distribusi sideload.

### Opsi B: Via USB + Flutter (developer)

```bash
git clone https://github.com/fadhalshulhan/nfc-card-reader.git
cd nfc-card-reader
flutter pub get
# HP: aktifkan Developer options + USB debugging
flutter devices
flutter run -d <android-device-id>
```

Atau install APK yang sudah di-build:

```bash
flutter build apk --release --split-per-abi
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## iPhone — tidak bisa “download APK”

Apple **tidak mengizinkan** install IPA sembarangan seperti Android, kecuali:

| Cara | Butuh | Cocok untuk |
|---|---|---|
| **Xcode → Run** ke iPhone | Mac + Xcode + kabel + Apple ID | Coba sendiri (gratis, 7 hari re-sign) |
| **TestFlight** | Apple Developer Program (berbayar ~USD 99/tahun) | Bagikan ke tester |
| **Firebase App Distribution / Diawi** | Build IPA bertanda tangan + trust profile | Internal tes |

### Opsi paling realistis (gratis, untuk HP sendiri)

1. Install **Xcode** penuh (bukan hanya Command Line Tools)
2. `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
3. Buka `ios/Runner.xcworkspace`
4. Signing & Capabilities:
   - pilih **Personal Team** / Apple ID
   - pastikan capability **Near Field Communication Tag Reading**
5. Colok iPhone, Trust komputer, izinkan Developer Mode (iOS 16+)
6. Run dari Xcode atau:

```bash
flutter run -d <iphone-device-id>
```

Tanpa Apple Developer Program berbayar, app biasanya hanya jalan ~7 hari lalu perlu di-install ulang dari Xcode.

### Kenapa belum ada link download iPhone di Releases?

Membangun IPA yang bisa di-install orang lain membutuhkan **sertifikat signing Apple**. Di mesin build saat ini full Xcode belum aktif, jadi release iOS belum diunggah. Android APK sudah bisa didistribusikan tanpa App Store.

---

## Layanan yang bisa “menampung” distribusi

| Platform | Android APK | iOS IPA |
|---|---|---|
| **GitHub Releases** | ✅ (dipakai di repo ini) | ❌ tanpa signing |
| **Firebase App Distribution** | ✅ | ✅ (perlu IPA signed) |
| **TestFlight** | — | ✅ (best practice) |
| **Play Store internal testing** | ✅ | — |
| **Diawi / InstallOnAir** | ✅ | ✅ (IPA + profile) |

Untuk sekarang: **Android = GitHub Releases**. **iPhone = Xcode/TestFlight** setelah signing siap.

---

## Uji NFC cepat

1. Aktifkan NFC
2. Buka app → Scan Kartu
3. Tempel e-money / kartu NFC fisik
4. Harapan realistis: **kartu terdeteksi + metadata**, saldo sering **“tidak tersedia”** (protokol bank proprietary — bukan bug UI)
