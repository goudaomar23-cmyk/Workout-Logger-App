import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/set_log_repository.dart';
import '../models/set_log_model.dart';
import 'set_log_state.dart';

class SetLogCubit extends Cubit<SetLogState> {
  final SetLogRepository _repository;

  SetLogCubit({SetLogRepository? repository})
    : _repository = repository ?? SetLogRepository(),
      super(const SetLogState());

  Future<void> loadDashboardMetrics() async {
    emit(
      state.copyWith(
        status: SetLogStatus.loading,
        clearErrorMessage: true,
        clearActionMessage: true,
      ),
    );

    try {
      final home = await _repository.getHomeMetrics();
      final progress = await _repository.getProgressMetrics();

      emit(
        state.copyWith(
          status: SetLogStatus.loaded,
          homeMetrics: home,
          progressMetrics: progress,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SetLogStatus.error,
          errorMessage: 'Failed to load metrics: $e',
        ),
      );
    }
  }

  Future<void> loadSetsForExercise(int exerciseId) async {
    emit(
      state.copyWith(
        status: SetLogStatus.loading,
        clearErrorMessage: true,
        clearActionMessage: true,
      ),
    );

    try {
      final sets = await _repository.getSetsForExercise(exerciseId);
      emit(state.copyWith(status: SetLogStatus.loaded, exerciseSets: sets));
    } catch (e) {
      emit(
        state.copyWith(
          status: SetLogStatus.error,
          errorMessage: 'Failed to load sets: $e',
        ),
      );
    }
  }

  Future<bool> addSetLog({
    required int exerciseId,
    required double weight,
    required int reps,
  }) async {
    if (weight <= 0 || reps <= 0) {
      emit(
        state.copyWith(
          errorMessage: 'Weight and reps must be greater than zero.',
        ),
      );
      return false;
    }

    try {
      final setLog = SetLogModel(
        exerciseId: exerciseId,
        weight: weight,
        reps: reps,
        createdAt: DateTime.now().toIso8601String(),
      );
      await _repository.insertSetLog(setLog);

      final sets = await _repository.getSetsForExercise(exerciseId);
      final home = await _repository.getHomeMetrics();
      final progress = await _repository.getProgressMetrics();

      emit(
        state.copyWith(
          status: SetLogStatus.loaded,
          exerciseSets: sets,
          homeMetrics: home,
          progressMetrics: progress,
          actionMessage: 'Set logged.',
        ),
      );
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to log set: $e'));
      return false;
    }
  }

  Future<bool> updateSetLog(SetLogModel setLog) async {
    if (setLog.weight <= 0 || setLog.reps <= 0) {
      emit(
        state.copyWith(
          errorMessage: 'Weight and reps must be greater than zero.',
        ),
      );
      return false;
    }

    try {
      await _repository.updateSetLog(setLog);

      final sets = await _repository.getSetsForExercise(setLog.exerciseId);
      final home = await _repository.getHomeMetrics();
      final progress = await _repository.getProgressMetrics();

      emit(
        state.copyWith(
          status: SetLogStatus.loaded,
          exerciseSets: sets,
          homeMetrics: home,
          progressMetrics: progress,
          actionMessage: 'Set updated.',
        ),
      );
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update set: $e'));
      return false;
    }
  }

  Future<bool> deleteSetLog({required int id, required int exerciseId}) async {
    try {
      await _repository.deleteSetLog(id);

      final sets = await _repository.getSetsForExercise(exerciseId);
      final home = await _repository.getHomeMetrics();
      final progress = await _repository.getProgressMetrics();

      emit(
        state.copyWith(
          status: SetLogStatus.loaded,
          exerciseSets: sets,
          homeMetrics: home,
          progressMetrics: progress,
          actionMessage: 'Set deleted.',
        ),
      );
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete set: $e'));
      return false;
    }
  }

  void clearMessages() {
    emit(state.copyWith(clearErrorMessage: true, clearActionMessage: true));
  }
}
