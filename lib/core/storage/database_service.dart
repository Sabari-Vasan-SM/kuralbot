import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static const String _dbName = 'kuralbot.db';
  static const int _dbVersion = 1;

  static const String appSettingsTable = 'app_settings';
  static const String userProfileTable = 'user_profile';

  Database? _db;

  bool get isInitialized => _db != null && _db!.isOpen;

  Future<void> init() async {
    if (isInitialized) return;

    final dbPath = await getDatabasesPath();
    final dbFilePath = join(dbPath, _dbName);

    _db = await openDatabase(
      dbFilePath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $appSettingsTable (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            theme_mode TEXT NOT NULL DEFAULT 'system',
            daily_notification_enabled INTEGER NOT NULL DEFAULT 1,
            reminder_time TEXT NOT NULL DEFAULT '07:00',
            has_completed_onboarding INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE $userProfileTable (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            name TEXT NOT NULL DEFAULT '',
            interest_section TEXT NOT NULL DEFAULT 'aram',
            preferred_commentary TEXT NOT NULL DEFAULT 'ta_mu_va',
            daily_goal INTEGER NOT NULL DEFAULT 1,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<Database> _ensureDb() async {
    if (!isInitialized) {
      await init();
    }
    return _db!;
  }

  Future<Map<String, dynamic>?> getSettings() async {
    final db = await _ensureDb();
    final rows = await db.query(
      appSettingsTable,
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> saveSettings(Map<String, dynamic> data) async {
    final db = await _ensureDb();
    await db.insert(
      appSettingsTable,
      <String, dynamic>{...data, 'id': 1},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final db = await _ensureDb();
    final rows = await db.query(
      userProfileTable,
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> saveProfile(Map<String, dynamic> data) async {
    final db = await _ensureDb();
    await db.insert(
      userProfileTable,
      <String, dynamic>{...data, 'id': 1},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}

final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService(),
);
