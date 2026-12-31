# PocketDocs — Cross-Platform Digital Document Wallet

**PocketDocs** is an independent, offline-first personal digital document wallet built with **Flutter**, **Dart**, **Material 3**, **Riverpod**, **SQLite (`sqflite`)**, and **AES-256-GCM** local encryption for **Android and iOS**.

> **Independence Notice:** PocketDocs is an independent personal document-management application. It is **not** affiliated with DigiLocker, UIDAI, or any government department, and never represents user-uploaded files as government-issued or verified.

---

## Features

- **5-Tab Navigation:** Home, Documents, Search, Activity, and Profile.
- **Splash & 3-Step Onboarding:** Branded royal-blue gradient splash screen and 3-slide onboarding flow.
- **Home Dashboard:** Welcome header, search shortcut, Add Document CTA, Quick Access cards (*My Documents*, *Recently Viewed*, *Demo Documents*, *Favorites*), 6 document categories with dynamic counts, and recently added documents.
- **Documents Management:** Grid & List view toggle, real-time search, category & favorite filters, and sorting (date newest/oldest, A–Z / Z–A).
- **Document Upload:** Import PDFs (`file_picker`), gallery images, or camera photos (`image_picker`) with file type/size validation (max 25 MB) and graceful permission handling (`permission_handler`).
- **Fictional Demo ID Card:** Dedicated UI-testing sample card generator with permanent `DEMO` watermark, `"DEMO — NOT A VALID ID"` banner, and `DEMO-0000-XXXX` identifier.
- **Document Details & Viewer:** Metadata view, rename, favorite, change category, delete confirmation, share (`share_plus`), in-memory decrypted PDF viewer (`pdfrx` with page navigation, zoom, fit-to-screen, full-screen), and image viewer (pinch-to-zoom, rotate 90°, full-screen).
- **Security & Privacy:**
  - AES-256-GCM local file encryption (`cryptography`) with a fresh 12-byte random nonce per file.
  - Encryption keys and salted SHA-256 PIN hashes stored in Android Keystore / iOS Keychain (`flutter_secure_storage`).
  - Face ID / Touch ID / Android biometric authentication (`local_auth`) with PIN fallback and automatic inactivity lock.
  - 100% offline in v1 — no cloud backend or external data transmission.

---

## Project Architecture

```text
lib/
  main.dart
  app.dart
  core/
    constants/        # App constants, categories, origin labels
    providers/        # Riverpod providers and state notifiers
    routing/          # GoRouter configuration & 5-tab shell
    security/         # AES-256-GCM encryption, PIN hashing, biometrics, key store
    theme/            # Material 3 Light & Dark themes
    utils/            # Formatters and file/PIN validators
    widgets/          # Reusable logo, badges, cards, empty states
  data/
    database/         # SQLite schema & migrations (documents, activity, profile, settings)
    models/           # Typed data models
    repositories/     # CRUD & query repositories
    services/         # Encrypted file vault & permissions
  features/
    onboarding/       # Splash & Onboarding screens
    home/             # Home Dashboard
    documents/        # Documents Grid/List screen
    upload/           # Add Document screen
    demo_document/    # Fictional Demo ID card creator & widget
    document_viewer/  # Document Details & PDF/Image/Demo Viewer
    search/           # Search with recent history & category chips
    activity/         # Local activity log
    profile/          # Profile, storage stats, & settings
    settings/         # Privacy & About screens
    authentication/   # PIN & Biometric Lock screen
```

---

## Setup & Dependency Installation

### Prerequisites
- Flutter SDK (`>=3.22.0`, Dart `>=3.4.0`)
- Xcode 15+ & CocoaPods (for iOS)
- Android Studio / Android SDK (API 24+, compileSdk 35)

### Install Dependencies
```bash
flutter pub get
```

### Run Automated Tests
```bash
flutter test
```

---

## Android Build Instructions

1. Ensure `android/local.properties` points to your Flutter and Android SDKs (generated automatically on `flutter pub get`).
2. Run in debug mode on an Android emulator or device:
   ```bash
   flutter run -d android
   ```
3. Build a release APK or App Bundle:
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```
   *(Configure release signing in `android/app/build.gradle.kts` before Play Store submission.)*

---

## iOS Build Instructions

1. Install iOS CocoaPods dependencies:
   ```bash
   cd ios && pod install && cd ..
   ```
2. Run on an iOS simulator or device:
   ```bash
   flutter run -d ios
   ```
3. Build an iOS archive for App Store distribution:
   ```bash
   flutter build ipa --release
   ```
   *(Open `ios/Runner.xcworkspace` in Xcode to configure your Apple Developer signing team and bundle identifier.)*
