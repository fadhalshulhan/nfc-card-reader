# NFC Card Reader

[![Release](https://img.shields.io/github/v/release/fadhalshulhan/nfc-card-reader?label=release)](https://github.com/fadhalshulhan/nfc-card-reader/releases/latest)
[![Version](https://img.shields.io/badge/version-1.0.0%2B1-blue)](./pubspec.yaml)

Production-oriented Flutter app that reads **real NFC hardware** metadata on Android and iOS, with a modular adapter architecture for Indonesian e-money cards.

> **Honest limitation:** detection ≠ balance. Most Indonesian bank e-money cards (BRIZZI, Mandiri e-Money, Flazz, TapCash, etc.) protect balance behind proprietary keys / issuer APIs. This app **never fakes balances**, never cracks keys, and never claims a brand from UID alone.

## Version

| Place | Value |
|---|---|
| Flutter package (`pubspec.yaml`) | `1.0.0+1` (`version` + `build number`) |
| GitHub Release / tag | [`v1.0.0`](https://github.com/fadhalshulhan/nfc-card-reader/releases/tag/v1.0.0) |

When you bump the app, update **both** `pubspec.yaml` and a matching GitHub tag/release (for example `1.0.1+2` → tag `v1.0.1`).

## Features

- Real NFC polling via [`flutter_nfc_kit`](https://pub.dev/packages/flutter_nfc_kit) `^3.6.2`
- NFC availability / disabled / timeout / tag-lost handling (Indonesian UI copy)
- Card detector + pluggable adapters (BRIZZI, Mandiri e-Money, Flazz, TapCash, KMT, JakCard, Unknown)
- Local scan history with Hive CE (offline, on-device only)
- Material 3 “Cek Saldo” UI, scan screen, detail + developer debug metadata
- Riverpod state management

## Requirements

- Flutter 3.24+ (developed with Flutter 3.44 / Dart 3.12)
- Android device with NFC (physical NFC required for real scans)
- iOS 13+ device with Core NFC (physical device; Simulator has no NFC)

## Install on your phone (no coding)

Full guide: **[INSTALL.md](INSTALL.md)**

- **Android:** download the APK from [Releases](https://github.com/fadhalshulhan/nfc-card-reader/releases) → install → enable NFC → Scan Kartu
- **iPhone:** cannot sideload like an APK; use Xcode / TestFlight (see INSTALL.md)

## Setup

```bash
cd nfc-card-reader
flutter pub get
flutter analyze
flutter test
```

### Android

Already configured:

- `android.permission.NFC`
- optional `android.hardware.nfc` (`required=false`)
- `minSdk = 24` (required by flutter_nfc_kit 3.6.2)
- Java/Kotlin 17

Run:

```bash
flutter run -d <android-device>
# or
flutter build apk --debug
```

### iOS

Configured:

- `NFCReaderUsageDescription`
- `Runner.entitlements` with NFC Tag Reader Session formats (`NDEF`, `TAG`)
- FeliCa system codes + ISO7816 select-identifiers in `Info.plist` (required before ISO18092 polling on older iOS — see flutter_nfc_kit docs)

**Requires full Xcode** (not only Command Line Tools) with a signing team. NFC entitlement will not work without proper Apple Developer signing.

In Xcode:

1. Open `ios/Runner.xcworkspace`
2. Signing & Capabilities → ensure **Near Field Communication Tag Reading** is present
3. Use a real Apple Developer team (NFC entitlement requires proper signing)

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
flutter build ios --no-codesign
# or on a signed device:
flutter run -d <ios-device>
```

## How to test with a physical NFC card

1. Enable NFC on the phone.
2. Launch the app → **Scan Kartu**.
3. Hold the card against the NFC antenna (usually rear upper area on Android; top edge on many iPhones).
4. Expect:
   - **Unknown NFC Card** or partial detection for typical Indonesian e-money (metadata shown, **no fake saldo**)
   - Full saldo UI **only** if a future adapter legitimately returns `CardReadSuccess` with `source: nfc`

## Architecture

```
lib/
  app/                 # MaterialApp + theme
  core/                # errors + hex/currency utils
  features/
    scanner/           # NFC service, repository, UI
    cards/             # CardDetector + adapters
    history/           # Hive local history
    settings/          # developer debug mode
```

Scan flow:

1. `FlutterNfcKit.nfcAvailability`
2. `FlutterNfcKit.poll()`
3. Normalize → `CardDetector` → `CardAdapter.readCard()`
4. `FlutterNfcKit.finish()` always in `finally`
5. Persist scan history locally

## What actually works today

| Capability | Status |
|---|---|
| Real NFC hardware poll | ✅ |
| Read UID / type / standard / ATQA / SAK / system code / NDEF flags | ✅ (platform-dependent) |
| Unknown card UI + debug dump | ✅ |
| Local scan history | ✅ |
| Brand claim from UID only | ❌ intentionally blocked |
| Balance for BRIZZI / Mandiri / Flazz / TapCash / KMT / JakCard | ❌ detection adapters only (partial/unsupported) — no proprietary key use |

### Card adapters

| Adapter | Balance | Notes |
|---|---|---|
| BRIZZI | Not readable | Activates only with reliable `confirmed_brand` / AID evidence |
| Mandiri e-Money | Not readable | Same |
| BCA Flazz | Not readable | Same |
| BNI TapCash | Not readable | Same |
| KMT | Not readable | Does **not** assume NFC-F ⇒ KMT |
| JakCard | Not readable | Same |
| Unknown | N/A | Default when evidence is insufficient |

## Security & privacy

- No server upload of card data
- No key extraction / brute force / cloning / emulation
- Card numbers masked in normal UI; full metadata only in developer mode (local)

## Scripts

```bash
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

## License

Private / personal project unless otherwise stated.
