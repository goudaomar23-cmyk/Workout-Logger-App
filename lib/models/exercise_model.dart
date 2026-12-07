class ExerciseModel {
  final int? id;
  final int workoutDayId;
  final String name;
  final double? targetWeight;
  final String? note;
  final String createdAt;
  final String? workoutDayName;
  final double? topWeight;

  const ExerciseModel({
    this.id,
    required this.workoutDayId,
    required this.name,
    this.targetWeight,
    this.note,
    required this.createdAt,
    this.workoutDayName,
    this.topWeight,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] as int?,
      workoutDayId: map['workout_day_id'] as int,
      name: map['name'] as String,
      targetWeight: (map['target_weight'] as num?)?.toDouble(),
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      workoutDayName: map['workout_day_name'] as String?,
      topWeight: (map['top_weight'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'workout_day_id': workoutDayId,
      'name': name,
      'target_weight': targetWeight,
      'note': note,
      'created_at': createdAt,
    };
  }

  ExerciseModel copyWith({
    int? id,
    int? workoutDayId,
    String? name,
    double? targetWeight,
    String? note,
    String? createdAt,
    String? workoutDayName,
    double? topWeight,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      workoutDayId: workoutDayId ?? this.workoutDayId,
      name: name ?? this.name,
      targetWeight: targetWeight ?? this.targetWeight,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      workoutDayName: workoutDayName ?? this.workoutDayName,
      topWeight: topWeight ?? this.topWeight,
    );
  }
}
