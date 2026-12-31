import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/profile_model.dart';

/// Repository managing the local user profile.
class ProfileRepository {
  ProfileRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  Future<ProfileModel> getProfile() async {
    final db = await _database.database;
    final rows = await db.query('profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      final fallback = ProfileModel(
        id: 1,
        displayName: 'PocketDocs User',
        createdAt: DateTime.now(),
      );
      await db.insert('profile', fallback.toMap());
      return fallback;
    }
    return ProfileModel.fromMap(rows.first);
  }

  Future<void> updateProfile(ProfileModel profile) async {
    final db = await _database.database;
    await db.update(
      'profile',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }
}
