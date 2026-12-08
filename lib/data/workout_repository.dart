import 'package:sqflite/sqflite.dart';

import '../models/exercise_model.dart';
import '../models/workout_day_model.dart';
import 'app_database.dart';

class WorkoutRepository {
  final AppDatabase _dbProvider;

  WorkoutRepository({AppDatabase? dbProvider})
    : _dbProvider = dbProvider ?? AppDatabase.instance;

  Future<int> insertWorkoutDay(WorkoutDayModel day) async {
    final db = await _dbProvider.database;
    return db.insert(
      AppDatabase.tableWorkoutDays,
      day.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateWorkoutDay(WorkoutDayModel day) async {
    if (day.id == null) {
      throw ArgumentError('Cannot update a WorkoutDayModel without an id.');
    }
    final db = await _dbProvider.database;
    return db.update(
      AppDatabase.tableWorkoutDays,
      day.toMap(),
      where: 'id = ?',
      whereArgs: [day.id],
    );
  }

  Future<int> deleteWorkoutDay(int id) async {
    final db = await _dbProvider.database;
    return db.delete(
      AppDatabase.tableWorkoutDays,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<WorkoutDayModel>> getWorkoutDaysWithCounts() async {
    final db = await _dbProvider.database;
    final rows = await db.rawQuery('''
      SELECT
        wd.id,
        wd.name,
        wd.icon_name,
        wd.note,
        wd.created_at,
        COUNT(e.id) AS exercise_count
      FROM ${AppDatabase.tableWorkoutDays} wd
      LEFT JOIN ${AppDatabase.tableExercises} e
        ON e.workout_day_id = wd.id
      GROUP BY wd.id
      ORDER BY wd.id ASC
    ''');

    return rows.map(WorkoutDayModel.fromMap).toList();
  }

  Future<int> insertExercise(ExerciseModel exercise) async {
    final db = await _dbProvider.database;
    return db.insert(
      AppDatabase.tableExercises,
      exercise.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateExercise(ExerciseModel exercise) async {
    if (exercise.id == null) {
      throw ArgumentError('Cannot update an ExerciseModel without an id.');
    }
    final db = await _dbProvider.database;
    return db.update(
      AppDatabase.tableExercises,
      exercise.toMap(),
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  Future<int> deleteExercise(int id) async {
    final db = await _dbProvider.database;
    return db.delete(
      AppDatabase.tableExercises,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<ExerciseModel?> getExerciseById(int id) async {
    final db = await _dbProvider.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        e.id,
        e.workout_day_id,
        e.name,
        e.target_weight,
        e.note,
        e.created_at,
        wd.name AS workout_day_name,
        MAX(sl.weight) AS top_weight
      FROM ${AppDatabase.tableExercises} e
      INNER JOIN ${AppDatabase.tableWorkoutDays} wd
        ON wd.id = e.workout_day_id
      LEFT JOIN ${AppDatabase.tableSetLogs} sl
        ON sl.exercise_id = e.id
      WHERE e.id = ?
      GROUP BY e.id
      LIMIT 1
    ''',
      [id],
    );

    if (rows.isEmpty) return null;
    return ExerciseModel.fromMap(rows.first);
  }

  Future<List<ExerciseModel>> getExercises({
    int? workoutDayId,
    String? searchQuery,
  }) async {
    final db = await _dbProvider.database;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (workoutDayId != null) {
      whereClauses.add('e.workout_day_id = ?');
      whereArgs.add(workoutDayId);
    }

    final trimmedQuery = searchQuery?.trim() ?? '';
    if (trimmedQuery.isNotEmpty) {
      whereClauses.add('LOWER(e.name) LIKE ?');
      whereArgs.add('%${trimmedQuery.toLowerCase()}%');
    }

    final whereSql = whereClauses.isEmpty
        ? ''
        : 'WHERE ${whereClauses.join(' AND ')}';

    final rows = await db.rawQuery('''
      SELECT
        e.id,
        e.workout_day_id,
        e.name,
        e.target_weight,
        e.note,
        e.created_at,
        wd.name AS workout_day_name,
        MAX(sl.weight) AS top_weight
      FROM ${AppDatabase.tableExercises} e
      INNER JOIN ${AppDatabase.tableWorkoutDays} wd
        ON wd.id = e.workout_day_id
      LEFT JOIN ${AppDatabase.tableSetLogs} sl
        ON sl.exercise_id = e.id
      $whereSql
      GROUP BY e.id
      ORDER BY e.id DESC
    ''', whereArgs);

    return rows.map(ExerciseModel.fromMap).toList();
  }
}
