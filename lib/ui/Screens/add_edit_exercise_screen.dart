import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/workout_cubit.dart';
import '../../models/exercise_model.dart';
import '../theme/app_theme.dart';

class AddEditExerciseScreen extends StatefulWidget {
  final ExerciseModel? exercise;
  final int? initialWorkoutDayId;

  const AddEditExerciseScreen({
    super.key,
    this.exercise,
    this.initialWorkoutDayId,
  });

  @override
  State<AddEditExerciseScreen> createState() => _AddEditExerciseScreenState();
}

class _AddEditExerciseScreenState extends State<AddEditExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetWeightController;
  late final TextEditingController _noteController;
  int? _selectedWorkoutDayId;
  bool _isSaving = false;

  bool get _isEditing => widget.exercise != null;

  @override
  void initState() {
    super.initState();
    final workoutDays = context.read<WorkoutCubit>().state.workoutDays;

    _nameController = TextEditingController(text: widget.exercise?.name ?? '');
    _targetWeightController = TextEditingController(
      text: widget.exercise?.targetWeight != null
          ? _formatWeight(widget.exercise!.targetWeight!)
          : '',
    );
    _noteController = TextEditingController(text: widget.exercise?.note ?? '');

    _selectedWorkoutDayId =
        widget.exercise?.workoutDayId ??
        widget.initialWorkoutDayId ??
        (workoutDays.isNotEmpty ? workoutDays.first.id : null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetWeightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatWeight(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  Future<void> _saveExercise() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    if (_selectedWorkoutDayId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create a workout day first.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final cubit = context.read<WorkoutCubit>();
    final parsedWeight = double.tryParse(_targetWeightController.text.trim());
    final noteText = _noteController.text.trim();
    bool success;

    if (_isEditing) {
      final updated = ExerciseModel(
        id: widget.exercise!.id,
        workoutDayId: _selectedWorkoutDayId!,
        name: _nameController.text.trim(),
        targetWeight: parsedWeight,
        note: noteText.isEmpty ? null : noteText,
        createdAt: widget.exercise!.createdAt,
      );
      success = await cubit.updateExercise(updated);
    } else {
      success = await cubit.addExercise(
        workoutDayId: _selectedWorkoutDayId!,
        name: _nameController.text.trim(),
        targetWeight: parsedWeight,
        note: noteText.isEmpty ? null : noteText,
      );
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workoutDays = context.watch<WorkoutCubit>().state.workoutDays;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Exercise' : 'Add Exercise',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    const Text(
                      'Exercise Name',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Bench Press, Squat, Lat Pulldown...',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an exercise name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Starting / Target Weight (kg)',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _targetWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(hintText: '80'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }
                        final parsed = double.tryParse(value.trim());
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid weight';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Workout Day',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (workoutDays.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text(
                          'No workout days available. Add one in the Workouts tab first.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: workoutDays.map((day) {
                          final isSelected = day.id == _selectedWorkoutDayId;
                          return ChoiceChip(
                            label: Text(day.name),
                            selected: isSelected,
                            showCheckmark: false,
                            onSelected: (_) {
                              setState(() {
                                _selectedWorkoutDayId = day.id;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 20),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Note',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Optional',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Pause at bottom, 3x8 reps...',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveExercise,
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
                  label: Text(_isEditing ? 'Update Exercise' : 'Save Exercise'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}