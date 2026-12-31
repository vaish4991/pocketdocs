import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/document_model.dart';

/// Sort options for the Documents screen.
enum DocumentSortOption {
  dateNewest('Newest First'),
  dateOldest('Oldest First'),
  titleAsc('Name (A–Z)'),
  titleDesc('Name (Z–A)');

  const DocumentSortOption(this.label);
  final String label;
}

/// Repository managing CRUD, search, and filtering for [DocumentModel].
class DocumentRepository {
  DocumentRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  Future<List<DocumentModel>> getAllDocuments({
    DocumentCategory? category,
    bool favoritesOnly = false,
    bool demoOnly = false,
    String? query,
    DocumentSortOption sort = DocumentSortOption.dateNewest,
  }) async {
    final db = await _database.database;

    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (category != null) {
      whereClauses.add('category = ?');
      whereArgs.add(category.id);
    }
    if (favoritesOnly) {
      whereClauses.add('is_favorite = 1');
    }
    if (demoOnly) {
      whereClauses.add('document_type = ?');
      whereArgs.add(DocumentOriginType.demoDocument.id);
    }
    if (query != null && query.trim().isNotEmpty) {
      final like = '%${query.trim().toLowerCase()}%';
      whereClauses.add(
        '(LOWER(title) LIKE ? OR LOWER(category) LIKE ? OR LOWER(tags) LIKE ? OR LOWER(description) LIKE ?)',
      );
      whereArgs.addAll([like, like, like, like]);
    }

    final orderBy = switch (sort) {
      DocumentSortOption.dateNewest => 'date_added DESC',
      DocumentSortOption.dateOldest => 'date_added ASC',
      DocumentSortOption.titleAsc => 'LOWER(title) ASC',
      DocumentSortOption.titleDesc => 'LOWER(title) DESC',
    };

    final rows = await db.query(
      'documents',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: orderBy,
    );

    return rows.map(DocumentModel.fromMap).toList();
  }

  Future<DocumentModel?> getDocumentById(String id) async {
    final db = await _database.database;
    final rows = await db.query(
      'documents',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DocumentModel.fromMap(rows.first);
  }

  Future<void> insertDocument(DocumentModel document) async {
    final db = await _database.database;
    await db.insert('documents', document.toMap());
  }

  Future<void> updateDocument(DocumentModel document) async {
    final db = await _database.database;
    await db.update(
      'documents',
      document.toMap(),
      where: 'id = ?',
      whereArgs: [document.id],
    );
  }

  Future<void> markAsViewed(String id) async {
    final db = await _database.database;
    await db.update(
      'documents',
      {'last_viewed': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final db = await _database.database;
    await db.update(
      'documents',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteDocument(String id) async {
    final db = await _database.database;
    await db.delete(
      'documents',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<DocumentCategory, int>> getCategoryCounts() async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      'SELECT category, COUNT(*) AS cnt FROM documents GROUP BY category',
    );
    final counts = {
      for (final cat in DocumentCategory.values) cat: 0,
    };
    for (final row in rows) {
      final cat = DocumentCategory.fromId(row['category'] as String);
      counts[cat] = (row['cnt'] as int?) ?? 0;
    }
    return counts;
  }

  Future<List<DocumentModel>> getRecentlyViewed({int limit = 10}) async {
    final db = await _database.database;
    final rows = await db.query(
      'documents',
      where: 'last_viewed IS NOT NULL',
      orderBy: 'last_viewed DESC',
      limit: limit,
    );
    return rows.map(DocumentModel.fromMap).toList();
  }
}
