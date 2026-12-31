import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/security/biometric_service.dart';
import 'package:pocketdocs/core/security/encryption_service.dart';
import 'package:pocketdocs/core/security/pin_service.dart';
import 'package:pocketdocs/core/security/secure_key_store.dart';
import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/activity_model.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';
import 'package:pocketdocs/data/models/document_model.dart';
import 'package:pocketdocs/data/models/profile_model.dart';
import 'package:pocketdocs/data/models/settings_model.dart';
import 'package:pocketdocs/data/repositories/activity_repository.dart';
import 'package:pocketdocs/data/repositories/document_repository.dart';
import 'package:pocketdocs/data/repositories/profile_repository.dart';
import 'package:pocketdocs/data/repositories/settings_repository.dart';
import 'package:pocketdocs/data/services/encrypted_file_storage_service.dart';
import 'package:pocketdocs/data/services/permission_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ---------------------------------------------------------------------------
// Core singletons
// ---------------------------------------------------------------------------

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final secureKeyStoreProvider = Provider<SecureKeyStore>((ref) {
  return FlutterSecureKeyStore();
});

final encryptionServiceProvider = Provider<EncryptionService>((ref) {
  return EncryptionService(keyStore: ref.watch(secureKeyStoreProvider));
});

final pinServiceProvider = Provider<PinService>((ref) {
  return PinService(keyStore: ref.watch(secureKeyStoreProvider));
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

final encryptedFileStorageProvider =
    Provider<EncryptedFileStorageService>((ref) {
  return EncryptedFileStorageService(
    encryptionService: ref.watch(encryptionServiceProvider),
  );
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

// ---------------------------------------------------------------------------
// Repositories
// ---------------------------------------------------------------------------

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository(database: ref.watch(appDatabaseProvider));
});

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(database: ref.watch(appDatabaseProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(database: ref.watch(appDatabaseProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(database: ref.watch(appDatabaseProvider));
});

// ---------------------------------------------------------------------------
// Documents State Notifier
// ---------------------------------------------------------------------------

final documentsProvider =
    AsyncNotifierProvider<DocumentsNotifier, List<DocumentModel>>(
  DocumentsNotifier.new,
);

class DocumentsNotifier extends AsyncNotifier<List<DocumentModel>> {
  @override
  Future<List<DocumentModel>> build() async {
    return ref.watch(documentRepositoryProvider).getAllDocuments();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(documentRepositoryProvider).getAllDocuments(),
    );
  }

  Future<DocumentModel> addUploadedDocument({
    required String title,
    required DocumentCategory category,
    required DocumentFileType fileType,
    required Uint8List plainBytes,
    String description = '',
    List<String> tags = const [],
  }) async {
    final id = _uuid.v4();
    final storage = ref.read(encryptedFileStorageProvider);
    final encryptedPath = await storage.saveEncryptedFile(
      documentId: id,
      plainBytes: plainBytes,
    );

    final doc = DocumentModel(
      id: id,
      title: title.trim(),
      category: category,
      filePath: encryptedPath,
      fileType: fileType,
      fileSize: plainBytes.length,
      description: description.trim(),
      tags: tags,
      isFavorite: false,
      documentType: DocumentOriginType.userUploaded,
      dateAdded: DateTime.now(),
    );

    await ref.read(documentRepositoryProvider).insertDocument(doc);
    await ref.read(activityNotifierProvider.notifier).log(
          type: ActivityType.added,
          documentId: doc.id,
          description: 'Added "${doc.title}" to ${doc.category.label}',
        );
    await refresh();
    return doc;
  }

  Future<DocumentModel> addDemoIdDocument({
    required String title,
    required DemoIdCardModel demoCard,
  }) async {
    final id = _uuid.v4();
    final bytes = demoCard.toUtf8Bytes();
    final storage = ref.read(encryptedFileStorageProvider);
    final encryptedPath = await storage.saveEncryptedFile(
      documentId: id,
      plainBytes: bytes,
    );

    final doc = DocumentModel(
      id: id,
      title: title.trim(),
      category: DocumentCategory.identity,
      filePath: encryptedPath,
      fileType: DocumentFileType.demoCard,
      fileSize: bytes.length,
      description: AppConstants.demoIdDisclaimer,
      tags: const ['demo', 'sample', 'ui-testing'],
      isFavorite: false,
      documentType: DocumentOriginType.demoDocument,
      dateAdded: DateTime.now(),
    );

    await ref.read(documentRepositoryProvider).insertDocument(doc);
    await ref.read(activityNotifierProvider.notifier).log(
          type: ActivityType.added,
          documentId: doc.id,
          description: 'Created fictional Demo ID card "${doc.title}"',
        );
    await refresh();
    return doc;
  }

  Future<void> renameDocument(DocumentModel doc, String newTitle) async {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty || trimmed == doc.title) return;
    final updated = doc.copyWith(title: trimmed);
    await ref.read(documentRepositoryProvider).updateDocument(updated);
    await ref.read(activityNotifierProvider.notifier).log(
          type: ActivityType.renamed,
          documentId: doc.id,
          description: 'Renamed "${doc.title}" to "$trimmed"',
        );
    await refresh();
  }

  Future<void> changeCategory(
    DocumentModel doc,
    DocumentCategory newCategory,
  ) async {
    if (newCategory == doc.category) return;
    final updated = doc.copyWith(category: newCategory);
    await ref.read(documentRepositoryProvider).updateDocument(updated);
    await ref.read(activityNotifierProvider.notifier).log(
          type: ActivityType.categoryChanged,
          documentId: doc.id,
          description: 'Moved "${doc.title}" to ${newCategory.label}',
        );
    await refresh();
  }

  Future<void> toggleFavorite(DocumentModel doc) async {
    final nextFav = !doc.isFavorite;
    await ref.read(documentRepositoryProvider).toggleFavorite(doc.id, nextFav);
    await ref.read(activityNotifierProvider.notifier).log(
          type: nextFav ? ActivityType.favorited : ActivityType.unfavorited,
          documentId: doc.id,
          description: nextFav
              ? 'Added "${doc.title}" to Favorites'
              : 'Removed "${doc.title}" from Favorites',
        );
    await refresh();
  }

  Future<void> markViewed(DocumentModel doc) async {
    await ref.read(documentRepositoryProvider).markAsViewed(doc.id);
    await ref.read(activityNotifierProvider.notifier).log(
          type: ActivityType.viewed,
          documentId: doc.id,
          description: 'Viewed "${doc.title}"',
        );
    await refresh();
  }

  Future<void> deleteDocument(DocumentModel doc) async {
    await ref.read(encryptedFileStorageProvider).deleteEncryptedFile(doc.filePath);
    await ref.read(documentRepositoryProvider).deleteDocument(doc.id);
    await ref.read(activityNotifierProvider.notifier).log(
          type: ActivityType.deleted,
          documentId: null,
          description: 'Deleted "${doc.title}"',
        );
    await refresh();
  }
}

final vaultStorageBytesProvider = FutureProvider<int>((ref) async {
  ref.watch(documentsProvider);
  return ref.watch(encryptedFileStorageProvider).getVaultStorageBytes();
});

// ---------------------------------------------------------------------------
// Activity State Notifier
// ---------------------------------------------------------------------------

final activityNotifierProvider =
    AsyncNotifierProvider<ActivityNotifier, List<ActivityModel>>(
  ActivityNotifier.new,
);

class ActivityNotifier extends AsyncNotifier<List<ActivityModel>> {
  @override
  Future<List<ActivityModel>> build() async {
    return ref.watch(activityRepositoryProvider).getRecentActivities();
  }

  Future<void> log({
    required ActivityType type,
    String? documentId,
    required String description,
  }) async {
    final entry = ActivityModel(
      id: _uuid.v4(),
      activityType: type,
      documentId: documentId,
      description: description,
      timestamp: DateTime.now(),
    );
    await ref.read(activityRepositoryProvider).logActivity(entry);
    state = await AsyncValue.guard(
      () => ref.read(activityRepositoryProvider).getRecentActivities(),
    );
  }

  Future<void> clearAll() async {
    await ref.read(activityRepositoryProvider).clearAllActivities();
    state = const AsyncData([]);
  }
}

// ---------------------------------------------------------------------------
// Profile & Settings State Notifiers
// ---------------------------------------------------------------------------

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileModel>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<ProfileModel> {
  @override
  Future<ProfileModel> build() async {
    return ref.watch(profileRepositoryProvider).getProfile();
  }

  Future<void> updateProfile({
    required String displayName,
    String? email,
    String? profileImagePath,
    bool clearProfileImage = false,
  }) async {
    final current = await future;
    final updated = current.copyWith(
      displayName: displayName.trim().isEmpty
          ? 'PocketDocs User'
          : displayName.trim(),
      email: (email != null && email.trim().isNotEmpty) ? email.trim() : null,
      clearEmail: email == null || email.trim().isEmpty,
      profileImagePath: profileImagePath,
      clearProfileImage: clearProfileImage,
    );
    await ref.read(profileRepositoryProvider).updateProfile(updated);
    state = AsyncData(updated);
  }
}

final settingsNotifierProvider =
    AsyncNotifierProvider<SettingsNotifier, SettingsModel>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<SettingsModel> {
  @override
  Future<SettingsModel> build() async {
    return ref.watch(settingsRepositoryProvider).getSettings();
  }

  Future<void> setDarkMode(bool enabled) async {
    final current = await future;
    final updated = current.copyWith(darkMode: enabled);
    await ref.read(settingsRepositoryProvider).updateSettings(updated);
    state = AsyncData(updated);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final current = await future;
    final updated = current.copyWith(biometricEnabled: enabled);
    await ref.read(settingsRepositoryProvider).updateSettings(updated);
    state = AsyncData(updated);
  }

  Future<void> setAutoLockEnabled(bool enabled) async {
    final current = await future;
    final updated = current.copyWith(autoLockEnabled: enabled);
    await ref.read(settingsRepositoryProvider).updateSettings(updated);
    state = AsyncData(updated);
  }

  Future<void> setAutoLockDuration(int seconds) async {
    final current = await future;
    final updated = current.copyWith(autoLockDuration: seconds);
    await ref.read(settingsRepositoryProvider).updateSettings(updated);
    state = AsyncData(updated);
  }
}

// ---------------------------------------------------------------------------
// Auth Lock & Recent Searches
// ---------------------------------------------------------------------------

final appLockedProvider = StateProvider<bool>((ref) => false);

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  return RecentSearchesNotifier();
});

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getStringList(AppConstants.prefRecentSearches) ?? [];
  }

  Future<void> addSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final updated = [
      trimmed,
      ...state.where((q) => q.toLowerCase() != trimmed.toLowerCase()),
    ].take(8).toList();
    state = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(AppConstants.prefRecentSearches, updated);
  }

  Future<void> clear() async {
    state = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefRecentSearches);
  }
}
