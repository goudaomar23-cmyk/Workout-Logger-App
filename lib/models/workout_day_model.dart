class WorkoutDayModel {
  final int? id;
  final String name;
  final String iconName;
  final String? note;
  final String createdAt;
  final int exerciseCount;

  const WorkoutDayModel({
    this.id,
    required this.name,
    required this.iconName,
    this.note,
    required this.createdAt,
    this.exerciseCount = 0,
  });

  factory WorkoutDayModel.fromMap(Map<String, dynamic> map) {
    return WorkoutDayModel(
      id: (map['id'] as num?)?.toInt(),
      name: map['name'] as String,
      iconName: (map['icon_name'] as String?) ?? 'fitness_center',
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      exerciseCount: (map['exercise_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon_name': iconName,
      'note': note,
      'created_at': createdAt,
    };
  }

  WorkoutDayModel copyWith({
    int? id,
    String? name,
    String? iconName,
    String? note,
    bool clearNote = false,
    String? createdAt,
    int? exerciseCount,
  }) {
    return WorkoutDayModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
      exerciseCount: exerciseCount ?? this.exerciseCount,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutDayModel &&
        other.id == id &&
        other.name == name &&
        other.iconName == iconName &&
        other.note == note &&
        other.createdAt == createdAt &&
        other.exerciseCount == exerciseCount;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, iconName, note, createdAt, exerciseCount);
}
