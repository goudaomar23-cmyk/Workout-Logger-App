import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/set_log_cubit.dart';
import '../../cubit/set_log_state.dart';
import '../../cubit/workout_cubit.dart';
import '../../data/app_database.dart';
import '../../data/set_log_repository.dart';
import '../../models/exercise_model.dart';
import '../../models/set_log_model.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import 'exercise_detail_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<SetLogCubit>();
    if (cubit.state.status == SetLogStatus.initial ||
        cubit.state.progressMetrics == null) {
      cubit.loadDashboardMetrics();
    }
  }

  String _formatWeight(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  List<WeeklyVolumePoint> _normalizeWeeklyPoints(
    List<WeeklyVolumePoint> points,
  ) {
    if (points.isEmpty) return const [];
    final trimmed = points.length > 6
        ? points.sublist(points.length - 6)
        : points;
    if (trimmed.length >= 2) return trimmed;

    return [
      const WeeklyVolumePoint(weekLabel: 'Prev', totalVolume: 0),
      trimmed.first,
    ];
  }

  double _computeGrowthPercent(List<WeeklyVolumePoint> points) {
    if (points.length < 2) return 0;
    final previous = points[points.length - 2].totalVolume;
    final current = points.last.totalVolume;
    if (previous <= 0) {
      return current > 0 ? 100 : 0;
    }
    return ((current - previous) / previous) * 100;
  }

  Future<void> _openExerciseDetail(
    BuildContext context,
    SetLogModel setLog,
  ) async {
    final workoutState = context.read<WorkoutCubit>().state;
    ExerciseModel? matchedExercise;
    for (final item in workoutState.exercises) {
      if (item.id == setLog.exerciseId) {
        matchedExercise = item;
        break;
      }
    }

    if (matchedExercise == null) {
      final db = await AppDatabase.instance.database;
      final rows = await db.query(
        AppDatabase.tableExercises,
        where: 'id = ?',
        whereArgs: [setLog.exerciseId],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        matchedExercise = ExerciseModel.fromMap(rows.first);
      }
    }

    if (matchedExercise == null || !context.mounted) return;

    String dayName = setLog.workoutDayName ?? 'Workout';
    for (final day in workoutState.workoutDays) {
      if (day.id == matchedExercise.workoutDayId) {
        dayName = day.name;
        break;
      }
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: matchedExercise!,
          workoutDayName: dayName,
        ),
      ),
    );

    if (context.mounted) {
      context.read<SetLogCubit>().loadDashboardMetrics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PROGRESS'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => context.read<SetLogCubit>().loadDashboardMetrics(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'All Time',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () => context.read<SetLogCubit>().loadDashboardMetrics(),
        child: BlocBuilder<SetLogCubit, SetLogState>(
          builder: (context, state) {
            if (state.status == SetLogStatus.loading &&
                state.progressMetrics == null &&
                state.homeMetrics == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state.status == SetLogStatus.error &&
                state.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              );
            }

            final progress = state.progressMetrics;
            final home = state.homeMetrics;

            final workoutsCount =
                progress?.workoutsCount ?? home?.workoutDaysCount ?? 0;
            final totalSets = progress?.totalSets ?? home?.totalSetsCount ?? 0;
            final bestPr = progress?.bestPr ?? home?.topPr ?? 0;

            final visibleWeeklyPoints = _normalizeWeeklyPoints(
              progress?.weeklyVolume ?? const [],
            );

            final growthPercent = _computeGrowthPercent(visibleWeeklyPoints);
            final recentSets = progress?.recentSets ?? const [];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Workouts',
                        value: '$workoutsCount',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(label: 'Total Sets', value: '$totalSets'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Best PR',
                        value: '${_formatWeight(bestPr)} kg',
                        highlightValue: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _WeeklyVolumeCard(
                  weeklyPoints: visibleWeeklyPoints,
                  growthPercent: growthPercent,
                ),
                const SizedBox(height: 22),
                const SectionHeader(
                  title: 'Recent Logged Sets',
                  trailingText: 'All exercises',
                ),
                const SizedBox(height: 10),
                if (recentSets.isEmpty)
                  const EmptyStateCard(
                    message: 'No sets logged yet. Log sets inside any exercise to track progress.',
                    textAlign: TextAlign.center,
                  )
                else
                  ...recentSets.map(
                    (setLog) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _RecentSetCard(
                        setLog: setLog,
                        formattedWeight: _formatWeight(setLog.weight),
                        onTap: () => _openExerciseDetail(context, setLog),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WeeklyVolumeCard extends StatelessWidget {
  final List<WeeklyVolumePoint> weeklyPoints;
  final double growthPercent;

  const _WeeklyVolumeCard({
    required this.weeklyPoints,
    required this.growthPercent,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = growthPercent >= 0;
    final badgeText =
        '${isPositive ? '+' : ''}${growthPercent.toStringAsFixed(1)}%';

    final chartValues = weeklyPoints.isEmpty
        ? const [0.0, 0.0, 0.0, 0.0]
        : weeklyPoints.map((e) => e.totalVolume).toList();

    final xLabels = weeklyPoints.isEmpty
        ? const ['W1', 'W2', 'W3', 'W4']
        : weeklyPoints.map((e) => e.weekLabel).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Volume Trend',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Total weight lifted per week',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: _VolumeChartPainter(values: chartValues),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: xLabels
                .map(
                  (label) => Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _VolumeChartPainter extends CustomPainter {
  final List<double> values;

  _VolumeChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (int i = 0; i < 3; i++) {
      final y = (size.height / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;

    final maxValue = values.reduce(math.max);
    final minValue = values.reduce(math.min);
    final range = maxValue - minValue;

    const horizontalPadding = 8.0;
    const verticalPadding = 12.0;
    final usableWidth = size.width - (horizontalPadding * 2);
    final usableHeight = size.height - (verticalPadding * 2);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : horizontalPadding + (usableWidth * i / (values.length - 1));

      final double normalized;
      if (maxValue <= 0) {
        normalized = 0.25;
      } else if (range == 0) {
        normalized = 0.65;
      } else {
        normalized = 0.2 + ((values[i] - minValue) / range) * 0.7;
      }

      final y = verticalPadding + usableHeight * (1 - normalized);
      points.add(Offset(x, y));
    }

    if (points.length > 1) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }

      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.28),
            AppColors.primary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(linePath, linePaint);
    }

    final outerDotPaint = Paint()..color = AppColors.primary;
    final innerDotPaint = Paint()..color = AppColors.surface;

    for (final point in points) {
      canvas.drawCircle(point, 4.5, outerDotPaint);
      canvas.drawCircle(point, 2.0, innerDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VolumeChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

class _RecentSetCard extends StatelessWidget {
  final SetLogModel setLog;
  final String formattedWeight;
  final VoidCallback onTap;

  const _RecentSetCard({
    required this.setLog,
    required this.formattedWeight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = setLog.workoutDayName != null
        ? '${setLog.reps} reps • ${setLog.workoutDayName}'
        : '${setLog.reps} reps';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    setLog.exerciseName ?? 'Exercise',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$formattedWeight kg',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
