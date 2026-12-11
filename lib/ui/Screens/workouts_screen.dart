import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/set_log_cubit.dart';
import '../../cubit/workout_cubit.dart';
import '../../cubit/workout_state.dart';
import '../../models/workout_day_model.dart';
import '../theme/app_theme.dart';
import '../widgets/action_icon_button.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/workout_icons.dart';
import 'add_edit_workout_day_screen.dart';

class WorkoutsScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;

  const WorkoutsScreen({super.key, required this.onNavigateToTab});

  Future<void> _openAddEditScreen(
    BuildContext context, {
    WorkoutDayModel? day,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddEditWorkoutDayScreen(workoutDay: day),
      ),
    );
    if (changed == true && context.mounted) {
      await context.read<SetLogCubit>().loadDashboardMetrics();
    }
  }

  Future<void> _confirmDelete(BuildContext context, WorkoutDayModel day) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          title: const Text(
            'Delete Workout Day',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            'Delete "${day.name}" and all its exercises and logged sets?',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted && day.id != null) {
      final deleted = await context.read<WorkoutCubit>().deleteWorkoutDay(
        day.id!,
      );
      if (deleted && context.mounted) {
        await context.read<SetLogCubit>().loadDashboardMetrics();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WORKOUTS')),
      body: BlocBuilder<WorkoutCubit, WorkoutState>(
        builder: (context, state) {
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () => context.read<WorkoutCubit>().loadWorkouts(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const SectionHeader(
                  title: 'Workout Days',
                  trailingText: 'Tap a day to view exercises',
                ),
                const SizedBox(height: 14),
                if (state.status == WorkoutStatus.loading &&
                    state.workoutDays.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (state.workoutDays.isEmpty)
                  const EmptyStateCard(
                    message: 'No workout days yet. Add your first split below.',
                    textAlign: TextAlign.center,
                  )
                else
                  ...state.workoutDays.map(
                    (day) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _WorkoutDayCard(
                        day: day,
                        onTap: () {
                          context.read<WorkoutCubit>().selectWorkoutDayFilter(
                            day.id,
                          );
                          onNavigateToTab(2);
                        },
                        onEdit: () => _openAddEditScreen(context, day: day),
                        onDelete: () => _confirmDelete(context, day),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openAddEditScreen(context),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text('Add Day'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WorkoutDayCard extends StatelessWidget {
  final WorkoutDayModel day;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WorkoutDayCard({
    required this.day,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = day.note != null && day.note!.isNotEmpty
        ? '${day.exerciseCount} exercises • ${day.note}'
        : '${day.exerciseCount} exercises';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                WorkoutIcons.getIcon(day.iconName),
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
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
            ActionIconButton.edit(onTap: onEdit),
            const SizedBox(width: 8),
            ActionIconButton.delete(onTap: onDelete),
          ],
        ),
      ),
    );
  }
}