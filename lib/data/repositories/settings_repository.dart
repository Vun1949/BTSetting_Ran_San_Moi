import 'package:sqflite/sqflite.dart';

import '../../models/game_settings.dart';
import '../db/app_database.dart';

class SettingsRepository {
  SettingsRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<GameSettings> load() async {
    final Database db = await _db.database;
    final rows = await db.query(
      'settings',
      where: 'id = ?',
      whereArgs: const [1],
      limit: 1,
    );

    if (rows.isEmpty) {
      final defaults = GameSettings.defaults();
      await db.insert('settings', defaults.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      return defaults;
    }

    return GameSettings.fromMap(rows.first);
  }

  Future<void> save(GameSettings settings) async {
    final Database db = await _db.database;
    await db.update(
      'settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: const [1],
    );
  }

  Future<void> updateHighScoreIfNeeded(int score) async {
    final current = await load();
    if (score <= current.highScore) return;
    await save(current.copyWith(highScore: score));
  }

  Future<void> saveLastScore(int score) async {
    final current = await load();
    await save(current.copyWith(lastScore: score));
  }
}

