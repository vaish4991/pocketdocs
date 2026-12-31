import 'package:flutter_test/flutter_test.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/activity_model.dart';
import 'package:pocketdocs/data/models/document_model.dart';
import 'package:pocketdocs/data/repositories/activity_repository.dart';
import 'package:pocketdocs/data/repositories/document_repository.dart';
import 'package:pocketdocs/data/repositories/profile_repository.dart';
import 'package:pocketdocs/data/repositories/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDb;
  late DocumentRepository docRepo;
  late ActivityRepository activityRepo;
  late ProfileRepository profileRepo;
  late SettingsRepository settingsRepo;

  setUp(() async {
    appDb = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: inMemoryDatabasePath,
    );
    docRepo = DocumentRepository(database: appDb);
    activityRepo = ActivityRepository(database: appDb);
    profileRepo = ProfileRepository(database: appDb);
    settingsRepo = SettingsRepository(database: appDb);
  });

  tearDown(() async {
    await appDb.close();
  });

  DocumentModel makeDoc({
    required String id,
    required String title,
    DocumentCategory category = DocumentCategory.personal,
    List<String> tags = const ['sample'],
    bool isFavorite = false,
    DocumentOriginType origin = DocumentOriginType.userUploaded,
  }) {
    return DocumentModel(
      id: id,
      title: title,
      category: category,
      filePath: '/tmp/$id.pdoc',
      fileType: DocumentFileType.pdf,
      fileSize: 2048,
      description: 'Test description for $title',
      tags: tags,
      isFavorite: isFavorite,
      documentType: origin,
      dateAdded: DateTime(2026, 1, 10),
    );
  }

  test('inserts, retrieves, updates, and deletes documents', () async {
    final doc = makeDoc(id: 'doc-1', title: 'University Transcript');
    await docRepo.insertDocument(doc);

    final fetched = await docRepo.getDocumentById('doc-1');
    expect(fetched, isNotNull);
    expect(fetched!.title, 'University Transcript');

    await docRepo.toggleFavorite('doc-1', true);
    final favDoc = await docRepo.getDocumentById('doc-1');
    expect(favDoc!.isFavorite, isTrue);

    await docRepo.deleteDocument('doc-1');
    expect(await docRepo.getDocumentById('doc-1'), isNull);
  });

  test('filters by category, favorites, demo, and search query', () async {
    await docRepo.insertDocument(
      makeDoc(
        id: '1',
        title: 'Rental Lease',
        category: DocumentCategory.personal,
        tags: ['house', '2026'],
      ),
    );
    await docRepo.insertDocument(
      makeDoc(
        id: '2',
        title: 'Car Insurance',
        category: DocumentCategory.vehicle,
        tags: ['auto', 'policy'],
        isFavorite: true,
      ),
    );
    await docRepo.insertDocument(
      makeDoc(
        id: '3',
        title: 'Demo ID Card',
        category: DocumentCategory.identity,
        origin: DocumentOriginType.demoDocument,
      ),
    );

    final vehicle = await docRepo.getAllDocuments(
      category: DocumentCategory.vehicle,
    );
    expect(vehicle.length, 1);
    expect(vehicle.first.id, '2');

    final favs = await docRepo.getAllDocuments(favoritesOnly: true);
    expect(favs.length, 1);
    expect(favs.first.id, '2');

    final demos = await docRepo.getAllDocuments(demoOnly: true);
    expect(demos.length, 1);
    expect(demos.first.id, '3');

    final byTag = await docRepo.getAllDocuments(query: 'policy');
    expect(byTag.length, 1);
    expect(byTag.first.id, '2');
  });

  test('logs activity and preserves entry when document is deleted', () async {
    final doc = makeDoc(id: 'doc-9', title: 'Tax Return');
    await docRepo.insertDocument(doc);
    await activityRepo.logActivity(
      ActivityModel(
        id: 'act-1',
        activityType: ActivityType.added,
        documentId: 'doc-9',
        description: 'Added Tax Return',
        timestamp: DateTime.now(),
      ),
    );

    await docRepo.deleteDocument('doc-9');
    final activities = await activityRepo.getRecentActivities();
    expect(activities.length, 1);
    expect(activities.first.documentId, isNull);
  });

  test('initializes default profile and settings', () async {
    final profile = await profileRepo.getProfile();
    expect(profile.displayName, 'PocketDocs User');

    final settings = await settingsRepo.getSettings();
    expect(settings.darkMode, isFalse);
    expect(settings.autoLockEnabled, isTrue);
  });
}
