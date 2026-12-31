import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Structured SQLite database for PocketDocs.
///
/// Tables:
/// - `documents`
/// - `activity` (foreign key to `documents.id` with ON DELETE SET NULL)
/// - `profile`
/// - `settings`
class AppDatabase {
  AppDatabase({
    DatabaseFactory? databaseFactoryOverride,
    String? databasePathOverride,
  })  : _factoryOverride = databaseFactoryOverride,
        _pathOverride = databasePathOverride;

  static const String _dbName = 'pocketdocs.db';
  static const int _dbVersion = 1;

  final DatabaseFactory? _factoryOverride;
  final String? _pathOverride;
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final factory = _factoryOverride ?? databaseFactory;
    final path = _pathOverride ?? p.join(await getDatabasesPath(), _dbName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE documents (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL,
        file_size INTEGER NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        tags TEXT NOT NULL DEFAULT '',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        document_type TEXT NOT NULL,
        date_added INTEGER NOT NULL,
        last_viewed INTEGER
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_documents_category ON documents(category)
    ''');
    await db.execute('''
      CREATE INDEX idx_documents_date_added ON documents(date_added DESC)
    ''');
    await db.execute('''
      CREATE INDEX idx_documents_favorite ON documents(is_favorite)
    ''');

    await db.execute('''
      CREATE TABLE activity (
        id TEXT PRIMARY KEY,
        activity_type TEXT NOT NULL,
        document_id TEXT,
        description TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_activity_timestamp ON activity(timestamp DESC)
    ''');

    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY,
        display_name TEXT NOT NULL,
        email TEXT,
        profile_image_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY,
        dark_mode INTEGER NOT NULL DEFAULT 0,
        biometric_enabled INTEGER NOT NULL DEFAULT 0,
        auto_lock_enabled INTEGER NOT NULL DEFAULT 1,
        auto_lock_duration INTEGER NOT NULL DEFAULT 120
      )
    ''');

    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('profile', {
      'id': 1,
      'display_name': 'PocketDocs User',
      'email': null,
      'profile_image_path': null,
      'created_at': now,
    });

    await db.insert('settings', {
      'id': 1,
      'dark_mode': 0,
      'biometric_enabled': 0,
      'auto_lock_enabled': 1,
      'auto_lock_duration': 120,
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future schema migrations go here.
  }

  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
      _db = null;
    }
  }
}
