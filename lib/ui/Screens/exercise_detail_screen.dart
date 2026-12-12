import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/set_log_cubit.dart';
import '../../cubit/set_log_state.dart';
import '../../data/app_database.dart';
import '../../models/exercise_model.dart';
import '../../models/set_log_model.dart';
import '../theme/app_theme.dart';
import '../widgets/action_icon_button.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final ExerciseModel exercise;
  final String workoutDayName;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.workoutDayName,
  });

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightController;
  final TextEditingController _repsController = TextEditingController();
  bool _isSaving = false;
  int? _resolvedExerciseId;

  @override
  void initState() {
    super.initState();
    _resolvedExerciseId = widget.exercise.id;
    _weightController = TextEditingController(
      text: widget.exercise.targetWeight != null
          ? _formatWeight(widget.exercise.targetWeight!)
          : '',
    );
    _loadInitialSets();
  }

  Future<int?> _ensureExerciseId() async {
    if (_resolvedExerciseId != null) return _resolvedExerciseId;
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      AppDatabase.tableExercises,
      columns: ['id'],
      where: 'name = ? AND workout_day_id = ?',
      whereArgs: [widget.exercise.name, widget.exercise.workoutDayId],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isNotEmpty) {
      _resolvedExerciseId = (rows.first['id'] as num?)?.toInt();
    }
    return _resolvedExerciseId;
  }

  Future<void> _loadInitialSets() async {
    final exerciseId = await _ensureExerciseId();
    if (exerciseId != null && mounted) {
      context.read<SetLogCubit>().loadSetsForExercise(exerciseId);
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  String _formatWeight(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  String _formatDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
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
    return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
  }

  Future<void> _saveSet() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final exerciseId = await _ensureExerciseId();
    if (!mounted) return;

    if (exerciseId == null) {
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not find exercise ID in database.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final weight = double.parse(_weightController.text.trim());
    final reps = int.parse(_repsController.text.trim());

    final cubit = context.read<SetLogCubit>();
    final success = await cubit.addSetLog(
      exerciseId: exerciseId,
      weight: weight,
      reps: reps,
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      _repsController.clear();
      await cubit.loadDashboardMetrics();
    }
  }

  Future<void> _showEditSetDialog(SetLogModel setLog) async {
    final editFormKey = GlobalKey<FormState>();
    final weightCtrl = TextEditingController(
      text: _formatWeight(setLog.weight),
    );
    final repsCtrl = TextEditingController(text: setLog.reps.toString());

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          title: const Text(
            'Edit Set',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Form(
            key: editFormKey,
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: weightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                    validator: (value) {
                      final parsed = double.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: repsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Reps'),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (!editFormKey.currentState!.validate()) return;
                final newWeight = double.parse(weightCtrl.text.trim());
                final newReps = int.parse(repsCtrl.text.trim());
                final editedSet = SetLogModel(
                  id: setLog.id,
                  exerciseId: setLog.exerciseId,
                  weight: newWeight,
                  reps: newReps,
                  createdAt: setLog.createdAt,
                  exerciseName: setLog.exerciseName,
                  workoutDayName: setLog.workoutDayName,
                );
                final ok = await context.read<SetLogCubit>().updateSetLog(
                  editedSet,
                );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(ok);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    weightCtrl.dispose();
    repsCtrl.dispose();

    if (updated == true && mounted) {
      await context.read<SetLogCubit>().loadDashboardMetrics();
    }
  }

  Future<void> _confirmDeleteSet(SetLogModel setLog) async {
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
            'Delete Set',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            'Delete ${_formatWeight(setLog.weight)} kg × ${setLog.reps} reps?',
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

    final exerciseId = await _ensureExerciseId();
    if (confirmed == true &&
        mounted &&
        setLog.id != null &&
        exerciseId != null) {
      final cubit = context.read<SetLogCubit>();
      final deleted = await cubit.deleteSetLog(
        id: setLog.id!,
        exerciseId: exerciseId,
      );
      if (deleted && mounted) {
        await cubit.loadDashboardMetrics();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SetLogCubit, SetLogState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.actionMessage != current.actionMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.danger,
            ),
          );
          context.read<SetLogCubit>().clearMessages();
        } else if (state.actionMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage!),
              backgroundColor: AppColors.surfaceLight,
              duration: const Duration(seconds: 1),
            ),
          );
          context.read<SetLogCubit>().clearMessages();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.exercise.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                widget.workoutDayName,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        body: BlocBuilder<SetLogCubit, SetLogState>(
          builder: (context, state) {
            final sets = state.exerciseSets;
            double bestWeight = 0;
            for (final item in sets) {
              if (item.weight > bestWeight) {
                bestWeight = item.weight;
              }
            }
            final lastSet = sets.isNotEmpty ? sets.first : null;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricColumn(
                          label: 'Best Weight',
                          value: '${_formatWeight(bestWeight)} kg',
                          highlight: true,
                        ),
                      ),
                      Expanded(
                        child: _MetricColumn(
                          label: 'Last Set',
                          value: lastSet != null
                              ? '${_formatWeight(lastSet.weight)} kg × ${lastSet.reps}'
                              : '--',
                        ),
                      ),
                      Expanded(
                        child: _MetricColumn(
                          label: 'Total Sets',
                          value: '${sets.length}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Log Set',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Weight (kg)',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _weightController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: const InputDecoration(
                                      hintText: '80',
                                      fillColor: AppColors.surfaceLight,
                                    ),
                                    validator: (value) {
                                      final parsed = double.tryParse(
                                        value?.trim() ?? '',
                                      );
                                      if (parsed == null || parsed <= 0) {
                                        return 'Enter weight';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Reps',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _repsController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      hintText: '8',
                                      fillColor: AppColors.surfaceLight,
                                    ),
                                    validator: (value) {
                                      final parsed = int.tryParse(
                                        value?.trim() ?? '',
                                      );
                                      if (parsed == null || parsed <= 0) {
                                        return 'Enter reps';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: _isSaving ? null : _saveSet,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 20),
                          label: const Text('Save Set'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const SectionHeader(
                  title: 'Logged Sets',
                  trailingText: 'Most recent',
                ),
                const SizedBox(height: 10),
                if (sets.isEmpty)
                  const EmptyStateCard(
                    message: 'No sets logged for this exercise yet.',
                    textAlign: TextAlign.center,
                  )
                else
                  ...sets.map(
                    (setLog) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _LoggedSetCard(
                        weightLabel: '${_formatWeight(setLog.weight)} kg',
                        repsLabel: '${setLog.reps} reps',
                        dateLabel: _formatDate(setLog.createdAt),
                        onEdit: () => _showEditSetDialog(setLog),
                        onDelete: () => _confirmDeleteSet(setLog),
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

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MetricColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: highlight ? AppColors.primary : AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _LoggedSetCard extends StatelessWidget {
  final String weightLabel;
  final String repsLabel;
  final String dateLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LoggedSetCard({
    required this.weightLabel,
    required this.repsLabel,
    required this.dateLabel,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: weightLabel,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: '  ×  $repsLabel',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ActionIconButton.edit(onTap: onEdit),
          const SizedBox(width: 8),
          ActionIconButton.delete(onTap: onDelete),
        ],
      ),
    );
  }
}
