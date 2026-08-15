# How to Install & Try on Your Phone

Public repo: https://github.com/fadhalshulhan/nfc-card-reader  
App version: **1.0.0** (`pubspec.yaml` → `1.0.0+1`)

NFC only works on a **physical phone with an NFC chip**. Emulators/simulators are usually not enough.

---

## Android — easiest (APK)

### Option A: Download from GitHub Releases (recommended)

1. Open: https://github.com/fadhalshulhan/nfc-card-reader/releases
2. Download the APK for your CPU:
   - most modern phones: `app-arm64-v8a-release.apk`
   - older 32-bit phones: `app-armeabi-v7a-release.apk`
3. On the phone: **Settings → Security** → allow installs from browser/Files
4. Open the APK → Install
5. Enable **NFC** in system settings
6. Open the app → **Scan Kartu** → hold the card against the back of the phone

> Note: this APK is signed with a **local release key**, not Play Store. Android may warn about “unknown sources” — normal for sideload installs.

### Option B: USB + Flutter (developers)

```bash
git clone https://github.com/fadhalshulhan/nfc-card-reader.git
cd nfc-card-reader
flutter pub get
# Phone: enable Developer options + USB debugging
flutter devices
flutter run -d <android-device-id>
```

Or install a built APK:

```bash
flutter build apk --release --split-per-abi
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## iPhone — you cannot “download an APK”

Apple does **not** allow arbitrary IPA installs like Android, except:

| Method | Needs | Best for |
|---|---|---|
| **Xcode → Run** to iPhone | Mac + Xcode + cable + Apple ID | Personal testing (free, ~7-day re-sign) |
| **TestFlight** | Apple Developer Program (~USD 99/year) | Sharing with testers |
| **Firebase App Distribution / Diawi** | Signed IPA + provisioning | Internal QA |

### Most realistic free path (your own iPhone)

1. Install full **Xcode** (not only Command Line Tools)
2. `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
3. Open `ios/Runner.xcworkspace`
4. Signing & Capabilities:
   - select **Personal Team** / Apple ID
   - ensure **Near Field Communication Tag Reading**
5. Plug in iPhone, Trust computer, enable Developer Mode (iOS 16+)
6. Run from Xcode or:

```bash
flutter run -d <iphone-device-id>
```

Without a paid Apple Developer Program membership, the app typically expires after ~7 days and must be reinstalled from Xcode.

### Why is there no iPhone download in Releases?

Shipping an installable IPA requires **Apple signing certificates**. This machine does not have full Xcode active for IPA distribution. Android APKs can be hosted without the App Store.

---

## Hosting / distribution options

| Platform | Android APK | iOS IPA |
|---|---|---|
| **GitHub Releases** | ✅ (used in this repo) | ❌ without signing |
| **Firebase App Distribution** | ✅ | ✅ (needs signed IPA) |
| **TestFlight** | — | ✅ (recommended) |
| **Play Store internal testing** | ✅ | — |
| **Diawi / InstallOnAir** | ✅ | ✅ (IPA + profile) |

Today: **Android = GitHub Releases**. **iPhone = Xcode / TestFlight** once signing is ready.

---

## Quick NFC check

1. Enable NFC
2. Open the app → Scan Kartu
3. Hold a physical e-money / NFC card
4. Realistic expectation: **card detected + metadata**; balance often **unavailable** (bank proprietary protocols — not a UI bug)
