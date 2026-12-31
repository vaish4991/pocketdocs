/// Core application constants for PocketDocs.
class AppConstants {
  AppConstants._();

  static const String appName = 'PocketDocs';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Your Personal Offline Document Wallet';

  /// Maximum allowed upload file size (25 MB).
  static const int maxFileSizeBytes = 25 * 1024 * 1024;

  /// Supported file extensions.
  static const List<String> allowedPdfExtensions = ['pdf'];
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
  ];

  /// Default auto-lock duration in seconds (2 minutes).
  static const int defaultAutoLockSeconds = 120;

  /// Available auto-lock duration options in seconds.
  static const List<int> autoLockOptionsSeconds = [30, 60, 120, 300, 600];

  /// SharedPreferences keys for non-sensitive UI flags.
  static const String prefOnboardingComplete = 'onboarding_complete';
  static const String prefRecentSearches = 'recent_searches';

  /// FlutterSecureStorage keys.
  static const String secureKeyMasterEncryption = 'pocketdocs_master_aes_key_v1';
  static const String secureKeyPinHash = 'pocketdocs_pin_hash_v1';
  static const String secureKeyPinSalt = 'pocketdocs_pin_salt_v1';
  static const String secureKeyAppLockEnabled = 'pocketdocs_app_lock_enabled_v1';

  /// Disclaimer strings (explicitly non-governmental).
  static const String independenceDisclaimer =
      'PocketDocs is an independent personal document-management application. '
      'It is not affiliated with DigiLocker, UIDAI, or any government department.';

  static const String demoIdBanner = 'DEMO — NOT A VALID ID';
  static const String demoIdDisclaimer =
      'This is a fictional sample card generated solely for UI testing and demonstration. '
      'It is NOT an official identity document and cannot be used as proof of identity.';
  static const String unverifiedUploadLabel = 'Uploaded by user — not verified';
}
