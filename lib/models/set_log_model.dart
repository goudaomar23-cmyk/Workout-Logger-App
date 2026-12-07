class SetLogModel {
  final int? id;
  final int exerciseId;
  final double weight;
  final int reps;
  final String createdAt;
  final String? exerciseName;
  final String? workoutDayName;

  const SetLogModel({
    this.id,
    required this.exerciseId,
    required this.weight,
    required this.reps,
    required this.createdAt,
    this.exerciseName,
    this.workoutDayName,
  });

  double get volume => weight * reps;

  factory SetLogModel.fromMap(Map<String, dynamic> map) {
    return SetLogModel(
      id: map['id'] as int?,
      exerciseId: map['exercise_id'] as int,
      weight: (map['weight'] as num).toDouble(),
      reps: map['reps'] as int,
      createdAt: map['created_at'] as String,
      exerciseName: map['exercise_name'] as String?,
      workoutDayName: map['workout_day_name'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'exercise_id': exerciseId,
      'weight': weight,
      'reps': reps,
      'created_at': createdAt,
    };
  }

  SetLogModel copyWith({
    int? id,
    int? exerciseId,
    double? weight,
    int? reps,
    String? createdAt,
    String? exerciseName,
    String? workoutDayName,
  }) {
    return SetLogModel(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      createdAt: createdAt ?? this.createdAt,
      exerciseName: exerciseName ?? this.exerciseName,
      workoutDayName: workoutDayName ?? this.workoutDayName,
    );
  }
}
