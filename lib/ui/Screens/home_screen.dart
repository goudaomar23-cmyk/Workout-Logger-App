import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/set_log_cubit.dart';
import '../../cubit/set_log_state.dart';
import '../../cubit/workout_cubit.dart';
import '../../cubit/workout_state.dart';
import '../../models/set_log_model.dart';
import '../../models/workout_day_model.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/workout_icons.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;

  const HomeScreen({super.key, required this.onNavigateToTab});

  String _formatWeight(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.all(4),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.fitness_center_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('HEAVIER'),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          await context.read<WorkoutCubit>().loadWorkouts();
          if (context.mounted) {
            await context.read<SetLogCubit>().loadDashboardMetrics();
          }
        },
        child: BlocBuilder<WorkoutCubit, WorkoutState>(
          builder: (context, workoutState) {
            return BlocBuilder<SetLogCubit, SetLogState>(
              builder: (context, setLogState) {
                final metrics = setLogState.homeMetrics;
                final lastSet = metrics?.lastLoggedSet;
                final splits = workoutState.workoutDays.take(3).toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    _QuickLogCard(
                      lastSet: lastSet,
                      onOpenSet: () => onNavigateToTab(2),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Workout Days',
                            value:
                                '${metrics?.workoutDaysCount ?? workoutState.workoutDays.length}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCard(
                            label: 'Total Sets',
                            value: '${metrics?.totalSetsCount ?? 0}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCard(
                            label: 'Top PR',
                            value: '${_formatWeight(metrics?.topPr ?? 0)} kg',
                            highlightValue: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: 'Quick Splits',
                      trailingText: 'View all',
                      onTrailingTap: () => onNavigateToTab(1),
                    ),
                    const SizedBox(height: 10),
                    if (splits.isEmpty)
                      EmptyStateCard(
                        message:
                            'No workout days yet. Tap View all to add one.',
                        onTap: () => onNavigateToTab(1),
                      )
                    else
                      Row(
                        children: List.generate(splits.length, (index) {
                          final day = splits[index];
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index < splits.length - 1 ? 10 : 0,
                              ),
                              child: _QuickSplitCard(
                                day: day,
                                onTap: () {
                                  context
                                      .read<WorkoutCubit>()
                                      .selectWorkoutDayFilter(day.id);
                                  onNavigateToTab(2);
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: 'Last Logged Set',
                      trailingText: 'History',
                      onTrailingTap: () => onNavigateToTab(3),
                    ),
                    const SizedBox(height: 10),
                    if (lastSet == null)
                      EmptyStateCard(
                        message:
                            'No sets logged yet. Start by opening an exercise.',
                        onTap: () => onNavigateToTab(2),
                      )
                    else
                      _LastLoggedSetCard(
                        setLog: lastSet,
                        formattedWeight: _formatWeight(lastSet.weight),
                        onTap: () => onNavigateToTab(3),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _QuickLogCard extends StatelessWidget {
  final SetLogModel? lastSet;
  final VoidCallback onOpenSet;

  const _QuickLogCard({required this.lastSet, required this.onOpenSet});

  @override
  Widget build(BuildContext context) {
    final subtitle = lastSet != null
        ? '${lastSet!.workoutDayName ?? 'Workout'} • ${lastSet!.exerciseName ?? 'Exercise'}'
        : 'Pick an exercise and log your next set';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GET STARTED',
                      style: TextStyle(
                        color: AppColors.onPrimary.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Quick Log',
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.onPrimary.withValues(alpha: 0.75),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: onOpenSet,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.onPrimary,
                foregroundColor: AppColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Open Set',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickSplitCard extends StatelessWidget {
  final WorkoutDayModel day;
  final VoidCallback onTap;

  const _QuickSplitCard({required this.day, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                WorkoutIcons.getIcon(day.iconName),
                color: AppColors.primary,
                size: 18,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              day.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.exerciseCount} exercises',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LastLoggedSetCard extends StatelessWidget {
  final SetLogModel setLog;
  final String formattedWeight;
  final VoidCallback onTap;

  const _LastLoggedSetCard({
    required this.setLog,
    required this.formattedWeight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
                    '$formattedWeight kg × ${setLog.reps} reps${setLog.workoutDayName != null ? ' • ${setLog.workoutDayName}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}