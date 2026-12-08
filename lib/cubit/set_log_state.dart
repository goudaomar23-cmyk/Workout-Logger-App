import '../data/set_log_repository.dart';
import '../models/set_log_model.dart';

enum SetLogStatus { initial, loading, loaded, error }

class SetLogState {
  final SetLogStatus status;
  final List<SetLogModel> exerciseSets;
  final HomeMetrics? homeMetrics;
  final ProgressMetrics? progressMetrics;
  final String? errorMessage;
  final String? actionMessage;

  const SetLogState({
    this.status = SetLogStatus.initial,
    this.exerciseSets = const [],
    this.homeMetrics,
    this.progressMetrics,
    this.errorMessage,
    this.actionMessage,
  });

  double? get exerciseTopWeight {
    if (exerciseSets.isEmpty) return null;
    double maxWeight = exerciseSets.first.weight;
    for (final setLog in exerciseSets) {
      if (setLog.weight > maxWeight) {
        maxWeight = setLog.weight;
      }
    }
    return maxWeight;
  }

  SetLogModel? get exerciseLastSet =>
      exerciseSets.isEmpty ? null : exerciseSets.first;

  int get exerciseTotalSets => exerciseSets.length;

  SetLogState copyWith({
    SetLogStatus? status,
    List<SetLogModel>? exerciseSets,
    HomeMetrics? homeMetrics,
    ProgressMetrics? progressMetrics,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return SetLogState(
      status: status ?? this.status,
      exerciseSets: exerciseSets ?? this.exerciseSets,
      homeMetrics: homeMetrics ?? this.homeMetrics,
      progressMetrics: progressMetrics ?? this.progressMetrics,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }
}
