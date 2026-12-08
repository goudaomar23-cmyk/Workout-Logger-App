import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/workout_repository.dart';
import '../models/exercise_model.dart';
import '../models/workout_day_model.dart';
import 'workout_state.dart';

class WorkoutCubit extends Cubit<WorkoutState> {
  final WorkoutRepository _repository;

  WorkoutCubit({WorkoutRepository? repository})
    : _repository = repository ?? WorkoutRepository(),
      super(const WorkoutState());

  Future<void> loadWorkouts() async {
    emit(
      state.copyWith(
        status: WorkoutStatus.loading,
        clearErrorMessage: true,
        clearActionMessage: true,
      ),
    );

    try {
      final days = await _repository.getWorkoutDaysWithCounts();
      final exercises = await _repository.getExercises(
        workoutDayId: state.selectedWorkoutDayId,
        searchQuery: state.searchQuery,
      );

      emit(
        state.copyWith(
          status: WorkoutStatus.loaded,
          workoutDays: days,
          exercises: exercises,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WorkoutStatus.error,
          errorMessage: 'Failed to load workout data: $e',
        ),
      );
    }
  }

  Future<void> selectWorkoutDayFilter(int? workoutDayId) async {
    final shouldClear = workoutDayId == null;
    emit(
      state.copyWith(
        status: WorkoutStatus.loading,
        selectedWorkoutDayId: workoutDayId,
        clearSelectedWorkoutDayId: shouldClear,
        clearErrorMessage: true,
      ),
    );

    try {
      final exercises = await _repository.getExercises(
        workoutDayId: workoutDayId,
        searchQuery: state.searchQuery,
      );
      emit(state.copyWith(status: WorkoutStatus.loaded, exercises: exercises));
    } catch (e) {
      emit(
        state.copyWith(
          status: WorkoutStatus.error,
          errorMessage: 'Failed to filter exercises: $e',
        ),
      );
    }
  }

  Future<void> searchExercises(String query) async {
    emit(state.copyWith(searchQuery: query, clearErrorMessage: true));

    try {
      final exercises = await _repository.getExercises(
        workoutDayId: state.selectedWorkoutDayId,
        searchQuery: query,
      );
      emit(state.copyWith(status: WorkoutStatus.loaded, exercises: exercises));
    } catch (e) {
      emit(
        state.copyWith(
          status: WorkoutStatus.error,
          errorMessage: 'Failed to search exercises: $e',
        ),
      );
    }
  }

  Future<bool> addWorkoutDay({
    required String name,
    required String iconName,
    String? note,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      emit(state.copyWith(errorMessage: 'Workout day name cannot be empty.'));
      return false;
    }

    try {
      final day = WorkoutDayModel(
        name: cleanName,
        iconName: iconName.trim().isEmpty ? 'fitness_center' : iconName.trim(),
        note: _normalizeOptionalText(note),
        createdAt: DateTime.now().toIso8601String(),
      );
      await _repository.insertWorkoutDay(day);
      await loadWorkouts();
      emit(state.copyWith(actionMessage: 'Workout day added.'));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to add workout day: $e'));
      return false;
    }
  }

  Future<bool> updateWorkoutDay(WorkoutDayModel day) async {
    final cleanName = day.name.trim();
    if (cleanName.isEmpty) {
      emit(state.copyWith(errorMessage: 'Workout day name cannot be empty.'));
      return false;
    }

    try {
      final updated = WorkoutDayModel(
        id: day.id,
        name: cleanName,
        iconName: day.iconName.trim().isEmpty
            ? 'fitness_center'
            : day.iconName.trim(),
        note: _normalizeOptionalText(day.note),
        createdAt: day.createdAt,
        exerciseCount: day.exerciseCount,
      );
      await _repository.updateWorkoutDay(updated);
      await loadWorkouts();
      emit(state.copyWith(actionMessage: 'Workout day updated.'));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update workout day: $e'));
      return false;
    }
  }

  Future<bool> deleteWorkoutDay(int id) async {
    try {
      await _repository.deleteWorkoutDay(id);
      if (state.selectedWorkoutDayId == id) {
        emit(state.copyWith(clearSelectedWorkoutDayId: true));
      }
      await loadWorkouts();
      emit(state.copyWith(actionMessage: 'Workout day deleted.'));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete workout day: $e'));
      return false;
    }
  }

  Future<bool> addExercise({
    required int workoutDayId,
    required String name,
    double? targetWeight,
    String? note,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      emit(state.copyWith(errorMessage: 'Exercise name cannot be empty.'));
      return false;
    }

    try {
      final exercise = ExerciseModel(
        workoutDayId: workoutDayId,
        name: cleanName,
        targetWeight: targetWeight,
        note: _normalizeOptionalText(note),
        createdAt: DateTime.now().toIso8601String(),
      );
      await _repository.insertExercise(exercise);
      await loadWorkouts();
      emit(state.copyWith(actionMessage: 'Exercise added.'));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to add exercise: $e'));
      return false;
    }
  }

  Future<bool> updateExercise(ExerciseModel exercise) async {
    final cleanName = exercise.name.trim();
    if (cleanName.isEmpty) {
      emit(state.copyWith(errorMessage: 'Exercise name cannot be empty.'));
      return false;
    }

    try {
      final updated = ExerciseModel(
        id: exercise.id,
        workoutDayId: exercise.workoutDayId,
        name: cleanName,
        targetWeight: exercise.targetWeight,
        note: _normalizeOptionalText(exercise.note),
        createdAt: exercise.createdAt,
        workoutDayName: exercise.workoutDayName,
        topWeight: exercise.topWeight,
      );
      await _repository.updateExercise(updated);
      await loadWorkouts();
      emit(state.copyWith(actionMessage: 'Exercise updated.'));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update exercise: $e'));
      return false;
    }
  }

  Future<bool> deleteExercise(int id) async {
    try {
      await _repository.deleteExercise(id);
      await loadWorkouts();
      emit(state.copyWith(actionMessage: 'Exercise deleted.'));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete exercise: $e'));
      return false;
    }
  }

  void clearMessages() {
    emit(state.copyWith(clearErrorMessage: true, clearActionMessage: true));
  }

  String? _normalizeOptionalText(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
