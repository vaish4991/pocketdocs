import 'package:pocketdocs/core/constants/document_categories.dart';

/// Represents a locally stored document in PocketDocs.
class DocumentModel {
  const DocumentModel({
    required this.id,
    required this.title,
    required this.category,
    required this.filePath,
    required this.fileType,
    required this.fileSize,
    required this.description,
    required this.tags,
    required this.isFavorite,
    required this.documentType,
    required this.dateAdded,
    this.lastViewed,
  });

  final String id;
  final String title;
  final DocumentCategory category;
  final String filePath;
  final DocumentFileType fileType;
  final int fileSize;
  final String description;
  final List<String> tags;
  final bool isFavorite;
  final DocumentOriginType documentType;
  final DateTime dateAdded;
  final DateTime? lastViewed;

  bool get isDemo => documentType == DocumentOriginType.demoDocument;

  DocumentModel copyWith({
    String? id,
    String? title,
    DocumentCategory? category,
    String? filePath,
    DocumentFileType? fileType,
    int? fileSize,
    String? description,
    List<String>? tags,
    bool? isFavorite,
    DocumentOriginType? documentType,
    DateTime? dateAdded,
    DateTime? lastViewed,
    bool clearLastViewed = false,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      documentType: documentType ?? this.documentType,
      dateAdded: dateAdded ?? this.dateAdded,
      lastViewed: clearLastViewed ? null : (lastViewed ?? this.lastViewed),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category.id,
      'file_path': filePath,
      'file_type': fileType.id,
      'file_size': fileSize,
      'description': description,
      'tags': tags.join(','),
      'is_favorite': isFavorite ? 1 : 0,
      'document_type': documentType.id,
      'date_added': dateAdded.millisecondsSinceEpoch,
      'last_viewed': lastViewed?.millisecondsSinceEpoch,
    };
  }

  factory DocumentModel.fromMap(Map<String, Object?> map) {
    final rawTags = (map['tags'] as String?) ?? '';
    final parsedTags = rawTags
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final lastViewedMs = map['last_viewed'] as int?;
    return DocumentModel(
      id: map['id'] as String,
      title: map['title'] as String,
      category: DocumentCategory.fromId(map['category'] as String),
      filePath: map['file_path'] as String,
      fileType: DocumentFileType.fromId(map['file_type'] as String),
      fileSize: map['file_size'] as int,
      description: (map['description'] as String?) ?? '',
      tags: parsedTags,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      documentType: DocumentOriginType.fromId(map['document_type'] as String),
      dateAdded: DateTime.fromMillisecondsSinceEpoch(map['date_added'] as int),
      lastViewed: lastViewedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(lastViewedMs)
          : null,
    );
  }
}
