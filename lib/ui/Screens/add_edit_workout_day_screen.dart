import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/workout_cubit.dart';
import '../../models/workout_day_model.dart';
import '../theme/app_theme.dart';
import '../widgets/workout_icons.dart';

class AddEditWorkoutDayScreen extends StatefulWidget {
  final WorkoutDayModel? workoutDay;

  const AddEditWorkoutDayScreen({super.key, this.workoutDay});

  @override
  State<AddEditWorkoutDayScreen> createState() =>
      _AddEditWorkoutDayScreenState();
}

class _AddEditWorkoutDayScreenState extends State<AddEditWorkoutDayScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  late String _selectedIconName;
  bool _isSaving = false;

  bool get _isEditing => widget.workoutDay != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.workoutDay?.name ?? '',
    );
    _noteController = TextEditingController(
      text: widget.workoutDay?.note ?? '',
    );
    _selectedIconName = widget.workoutDay?.iconName ?? 'bolt';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveDay() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final cubit = context.read<WorkoutCubit>();
    bool success;

    if (_isEditing) {
      final updated = WorkoutDayModel(
        id: widget.workoutDay!.id,
        name: _nameController.text.trim(),
        iconName: _selectedIconName,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        createdAt: widget.workoutDay!.createdAt,
        exerciseCount: widget.workoutDay!.exerciseCount,
      );
      success = await cubit.updateWorkoutDay(updated);
    } else {
      success = await cubit.addWorkoutDay(
        name: _nameController.text.trim(),
        iconName: _selectedIconName,
        note: _noteController.text.trim(),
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
    final iconEntries = WorkoutIcons.icons.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Workout Day' : 'Add Workout Day',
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
                      'Day Name',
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
                        hintText: 'Push, Pull, Legs, Upper...',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a workout day name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Choose Icon',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: iconEntries.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.5,
                            ),
                        itemBuilder: (context, index) {
                          final entry = iconEntries[index];
                          final isSelected = entry.key == _selectedIconName;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedIconName = entry.key;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                color: isSelected
                                    ? AppColors.onPrimary
                                    : AppColors.textSecondary,
                                size: 24,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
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
                        hintText: 'Chest, Shoulders & Triceps',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveDay,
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
                  label: Text(_isEditing ? 'Update Day' : 'Save Day'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}