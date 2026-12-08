import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static Database? _database;

  static const String _dbName = 'heavier_workout.db';
  static const int _dbVersion = 1;

  static const String tableWorkoutDays = 'workout_days';
  static const String tableExercises = 'exercises';
  static const String tableSetLogs = 'set_logs';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON;');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableWorkoutDays (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_name TEXT NOT NULL DEFAULT 'fitness_center',
        note TEXT,
        created_at TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE $tableExercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workout_day_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        target_weight REAL,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (workout_day_id)
          REFERENCES $tableWorkoutDays (id)
          ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE $tableSetLogs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL,
        weight REAL NOT NULL,
        reps INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (exercise_id)
          REFERENCES $tableExercises (id)
          ON DELETE CASCADE
      );
    ''');

    await db.execute(
      'CREATE INDEX idx_exercises_day_id ON $tableExercises(workout_day_id);',
    );
    await db.execute(
      'CREATE INDEX idx_set_logs_exercise_id ON $tableSetLogs(exercise_id);',
    );
    await db.execute(
      'CREATE INDEX idx_set_logs_created_at ON $tableSetLogs(created_at);',
    );
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
