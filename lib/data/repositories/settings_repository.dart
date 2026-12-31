import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/settings_model.dart';

/// Repository managing local app settings.
class SettingsRepository {
  SettingsRepository({required AppDatabase database}) : _database = database;

  final AppDatabase _database;

  Future<SettingsModel> getSettings() async {
    final db = await _database.database;
    final rows = await db.query('settings', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      final defaults = SettingsModel.defaults();
      await db.insert('settings', defaults.toMap());
      return defaults;
    }
    return SettingsModel.fromMap(rows.first);
  }

  Future<void> updateSettings(SettingsModel settings) async {
    final db = await _database.database;
    await db.update(
      'settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [settings.id],
    );
  }
}
