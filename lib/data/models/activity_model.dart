/// Types of locally logged user actions in PocketDocs.
enum ActivityType {
  added(id: 'added', label: 'Document Added'),
  renamed(id: 'renamed', label: 'Document Renamed'),
  viewed(id: 'viewed', label: 'Document Viewed'),
  deleted(id: 'deleted', label: 'Document Deleted'),
  favorited(id: 'favorited', label: 'Added to Favorites'),
  unfavorited(id: 'unfavorited', label: 'Removed from Favorites'),
  categoryChanged(id: 'category_changed', label: 'Category Updated');

  const ActivityType({required this.id, required this.label});

  final String id;
  final String label;

  static ActivityType fromId(String id) {
    return ActivityType.values.firstWhere(
      (a) => a.id == id,
      orElse: () => ActivityType.viewed,
    );
  }
}

/// Represents a local audit/activity entry.
class ActivityModel {
  const ActivityModel({
    required this.id,
    required this.activityType,
    this.documentId,
    required this.description,
    required this.timestamp,
  });

  final String id;
  final ActivityType activityType;
  final String? documentId;
  final String description;
  final DateTime timestamp;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'activity_type': activityType.id,
      'document_id': documentId,
      'description': description,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory ActivityModel.fromMap(Map<String, Object?> map) {
    return ActivityModel(
      id: map['id'] as String,
      activityType: ActivityType.fromId(map['activity_type'] as String),
      documentId: map['document_id'] as String?,
      description: map['description'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }
}
