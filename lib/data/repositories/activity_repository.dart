import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/activity_model.dart';

/// Repository managing locally recorded user activity events.
class ActivityRepository {
  ActivityRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  Future<List<ActivityModel>> getRecentActivities({int limit = 100}) async {
    final db = await _database.database;
    final rows = await db.query(
      'activity',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map(ActivityModel.fromMap).toList();
  }

  Future<void> logActivity(ActivityModel activity) async {
    final db = await _database.database;
    await db.insert('activity', activity.toMap());
  }

  Future<void> clearAllActivities() async {
    final db = await _database.database;
    await db.delete('activity');
  }
}
