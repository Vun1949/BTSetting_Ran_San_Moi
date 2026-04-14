import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const _dbName = 'bt_setting_game.db';
  static const _dbVersion = 1;

  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    final opened = await _open();
    _db = opened;
    return opened;
  }

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE settings(
  id INTEGER PRIMARY KEY,
  sound_enabled INTEGER NOT NULL,
  autosave_enabled INTEGER NOT NULL,
  volume REAL NOT NULL,
  high_score INTEGER NOT NULL,
  last_score INTEGER NOT NULL
)
''');

        // Seed default row id=1
        await db.insert('settings', {
          'id': 1,
          'sound_enabled': 1,
          'autosave_enabled': 1,
          'volume': 0.3,
          'high_score': 0,
          'last_score': 0,
        });
      },
    );
  }
}

