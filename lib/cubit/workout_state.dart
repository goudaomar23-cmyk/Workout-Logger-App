import '../models/exercise_model.dart';
import '../models/workout_day_model.dart';

enum WorkoutStatus { initial, loading, loaded, error }

class WorkoutState {
  final WorkoutStatus status;
  final List<WorkoutDayModel> workoutDays;
  final List<ExerciseModel> exercises;
  final int? selectedWorkoutDayId;
  final String searchQuery;
  final String? errorMessage;
  final String? actionMessage;

  const WorkoutState({
    this.status = WorkoutStatus.initial,
    this.workoutDays = const [],
    this.exercises = const [],
    this.selectedWorkoutDayId,
    this.searchQuery = '',
    this.errorMessage,
    this.actionMessage,
  });

  WorkoutState copyWith({
    WorkoutStatus? status,
    List<WorkoutDayModel>? workoutDays,
    List<ExerciseModel>? exercises,
    int? selectedWorkoutDayId,
    bool clearSelectedWorkoutDayId = false,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return WorkoutState(
      status: status ?? this.status,
      workoutDays: workoutDays ?? this.workoutDays,
      exercises: exercises ?? this.exercises,
      selectedWorkoutDayId: clearSelectedWorkoutDayId
          ? null
          : (selectedWorkoutDayId ?? this.selectedWorkoutDayId),
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }
}
