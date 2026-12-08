import 'package:sqflite/sqflite.dart';

import '../models/set_log_model.dart';
import 'app_database.dart';

class WeeklyVolumePoint {
  final String weekLabel;
  final double totalVolume;

  const WeeklyVolumePoint({required this.weekLabel, required this.totalVolume});
}

class ProgressMetrics {
  final int workoutsCount;
  final int totalSets;
  final double bestPr;
  final List<WeeklyVolumePoint> weeklyVolume;
  final List<SetLogModel> recentSets;

  const ProgressMetrics({
    required this.workoutsCount,
    required this.totalSets,
    required this.bestPr,
    required this.weeklyVolume,
    required this.recentSets,
  });
}

class HomeMetrics {
  final int workoutDaysCount;
  final int totalSetsCount;
  final double topPr;
  final SetLogModel? lastLoggedSet;

  const HomeMetrics({
    required this.workoutDaysCount,
    required this.totalSetsCount,
    required this.topPr,
    this.lastLoggedSet,
  });
}

class SetLogRepository {
  final AppDatabase _dbProvider;

  SetLogRepository({AppDatabase? dbProvider})
    : _dbProvider = dbProvider ?? AppDatabase.instance;

  Future<int> insertSetLog(SetLogModel setLog) async {
    final db = await _dbProvider.database;
    return db.insert(
      AppDatabase.tableSetLogs,
      setLog.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateSetLog(SetLogModel setLog) async {
    if (setLog.id == null) {
      throw ArgumentError('Cannot update a SetLogModel without an id.');
    }
    final db = await _dbProvider.database;
    return db.update(
      AppDatabase.tableSetLogs,
      setLog.toMap(),
      where: 'id = ?',
      whereArgs: [setLog.id],
    );
  }

  Future<int> deleteSetLog(int id) async {
    final db = await _dbProvider.database;
    return db.delete(
      AppDatabase.tableSetLogs,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<SetLogModel>> getSetsForExercise(int exerciseId) async {
    final db = await _dbProvider.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        sl.id,
        sl.exercise_id,
        sl.weight,
        sl.reps,
        sl.created_at,
        e.name AS exercise_name,
        wd.name AS workout_day_name
      FROM ${AppDatabase.tableSetLogs} sl
      INNER JOIN ${AppDatabase.tableExercises} e
        ON e.id = sl.exercise_id
      INNER JOIN ${AppDatabase.tableWorkoutDays} wd
        ON wd.id = e.workout_day_id
      WHERE sl.exercise_id = ?
      ORDER BY sl.created_at DESC, sl.id DESC
    ''',
      [exerciseId],
    );

    return rows.map(SetLogModel.fromMap).toList();
  }

  Future<HomeMetrics> getHomeMetrics() async {
    final db = await _dbProvider.database;

    final daysResult = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM ${AppDatabase.tableWorkoutDays}',
    );
    final workoutDaysCount = (daysResult.first['count'] as num?)?.toInt() ?? 0;

    final setsSummary = await db.rawQuery('''
      SELECT
        COUNT(*) AS total_sets,
        MAX(weight) AS top_pr
      FROM ${AppDatabase.tableSetLogs}
    ''');
    final totalSetsCount =
        (setsSummary.first['total_sets'] as num?)?.toInt() ?? 0;
    final topPr = ((setsSummary.first['top_pr'] as num?) ?? 0).toDouble();

    final lastSetRows = await db.rawQuery('''
      SELECT
        sl.id,
        sl.exercise_id,
        sl.weight,
        sl.reps,
        sl.created_at,
        e.name AS exercise_name,
        wd.name AS workout_day_name
      FROM ${AppDatabase.tableSetLogs} sl
      INNER JOIN ${AppDatabase.tableExercises} e
        ON e.id = sl.exercise_id
      INNER JOIN ${AppDatabase.tableWorkoutDays} wd
        ON wd.id = e.workout_day_id
      ORDER BY sl.created_at DESC, sl.id DESC
      LIMIT 1
    ''');

    final lastLoggedSet = lastSetRows.isEmpty
        ? null
        : SetLogModel.fromMap(lastSetRows.first);

    return HomeMetrics(
      workoutDaysCount: workoutDaysCount,
      totalSetsCount: totalSetsCount,
      topPr: topPr,
      lastLoggedSet: lastLoggedSet,
    );
  }

  Future<ProgressMetrics> getProgressMetrics({int recentLimit = 10}) async {
    final db = await _dbProvider.database;

    final allRows = await db.rawQuery('''
      SELECT
        sl.id,
        sl.exercise_id,
        sl.weight,
        sl.reps,
        sl.created_at,
        e.name AS exercise_name,
        wd.name AS workout_day_name
      FROM ${AppDatabase.tableSetLogs} sl
      INNER JOIN ${AppDatabase.tableExercises} e
        ON e.id = sl.exercise_id
      INNER JOIN ${AppDatabase.tableWorkoutDays} wd
        ON wd.id = e.workout_day_id
      ORDER BY sl.created_at DESC, sl.id DESC
    ''');

    final allSets = allRows.map(SetLogModel.fromMap).toList();

    final distinctWorkoutDays = <String>{};
    double bestPr = 0;
    final volumeByWeekStart = <DateTime, double>{};

    for (final setLog in allSets) {
      if (setLog.weight > bestPr) {
        bestPr = setLog.weight;
      }

      final parsed = DateTime.tryParse(setLog.createdAt);
      if (parsed != null) {
        final localDate = parsed.toLocal();
        final dayKey =
            '${localDate.year}-${localDate.month.toString().padLeft(2, '0')}-${localDate.day.toString().padLeft(2, '0')}';
        distinctWorkoutDays.add(dayKey);

        final dateOnly = DateTime(
          localDate.year,
          localDate.month,
          localDate.day,
        );
        final daysFromMonday = dateOnly.weekday - DateTime.monday;
        final weekStart = dateOnly.subtract(Duration(days: daysFromMonday));

        volumeByWeekStart[weekStart] =
            (volumeByWeekStart[weekStart] ?? 0) + setLog.volume;
      }
    }

    final sortedWeeks = volumeByWeekStart.keys.toList()..sort();
    final weeklyVolume = sortedWeeks.map((weekStart) {
      final label = '${_monthShort(weekStart.month)} ${weekStart.day}';
      return WeeklyVolumePoint(
        weekLabel: label,
        totalVolume: volumeByWeekStart[weekStart] ?? 0,
      );
    }).toList();

    final recentSets = allSets.take(recentLimit).toList();

    return ProgressMetrics(
      workoutsCount: distinctWorkoutDays.length,
      totalSets: allSets.length,
      bestPr: bestPr,
      weeklyVolume: weeklyVolume,
      recentSets: recentSets,
    );
  }

  String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }
}
