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
      id: (map['id'] as num?)?.toInt(),
      workoutDayId: (map['workout_day_id'] as num).toInt(),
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
    bool clearTargetWeight = false,
    String? note,
    bool clearNote = false,
    String? createdAt,
    String? workoutDayName,
    double? topWeight,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      workoutDayId: workoutDayId ?? this.workoutDayId,
      name: name ?? this.name,
      targetWeight: clearTargetWeight
          ? null
          : (targetWeight ?? this.targetWeight),
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
      workoutDayName: workoutDayName ?? this.workoutDayName,
      topWeight: topWeight ?? this.topWeight,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseModel &&
        other.id == id &&
        other.workoutDayId == workoutDayId &&
        other.name == name &&
        other.targetWeight == targetWeight &&
        other.note == note &&
        other.createdAt == createdAt &&
        other.workoutDayName == workoutDayName &&
        other.topWeight == topWeight;
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutDayId,
    name,
    targetWeight,
    note,
    createdAt,
    workoutDayName,
    topWeight,
  );
}
