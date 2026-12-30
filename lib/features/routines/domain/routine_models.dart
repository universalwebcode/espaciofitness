import '../../../core/widgets/level_chip.dart';

class GymRoutineSummary {
  const GymRoutineSummary({
    required this.id,
    required this.gymId,
    required this.title,
    required this.level,
    required this.exerciseCount,
    required this.createdAt,
    this.description,
    this.goal,
    this.estimatedMinutes,
  });

  final String id;
  final String gymId;
  final String title;
  final String? description;
  final RoutineLevel level;
  final String? goal;
  final int? estimatedMinutes;
  final int exerciseCount;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'gym_id': gymId,
      'title': title,
      'description': description,
      'level': level.name,
      'goal': goal,
      'estimated_minutes': estimatedMinutes,
      'exercise_count': exerciseCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory GymRoutineSummary.fromJson(Map<String, dynamic> json) {
    return GymRoutineSummary(
      id: json['id'] as String,
      gymId: json['gym_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      level: parseRoutineLevel(json['level'] as String?),
      goal: json['goal'] as String?,
      estimatedMinutes: json['estimated_minutes'] as int?,
      exerciseCount: json['exercise_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class RoutineExerciseItem {
  const RoutineExerciseItem({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.position,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.notes,
    this.muscleGroup,
    this.equipment,
  });

  final String id;
  final String exerciseId;
  final String name;
  final int position;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? notes;
  final String? muscleGroup;
  final String? equipment;

  RoutineExerciseItem copyWith({
    int? sets,
    int? reps,
    int? restSeconds,
    String? notes,
  }) {
    return RoutineExerciseItem(
      id: id,
      exerciseId: exerciseId,
      name: name,
      position: position,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      notes: notes ?? this.notes,
      muscleGroup: muscleGroup,
      equipment: equipment,
    );
  }
}

class RoutineDetail {
  const RoutineDetail({
    required this.id,
    required this.gymId,
    required this.title,
    required this.level,
    required this.isGymRoutine,
    required this.exercises,
    this.description,
    this.goal,
    this.estimatedMinutes,
    this.ownerUserId,
  });

  final String id;
  final String gymId;
  final String title;
  final String? description;
  final RoutineLevel level;
  final String? goal;
  final int? estimatedMinutes;
  final bool isGymRoutine;
  final String? ownerUserId;
  final List<RoutineExerciseItem> exercises;

  bool canEdit(String? userId) =>
      !isGymRoutine && userId != null && ownerUserId == userId;
}

class ExerciseDetail {
  const ExerciseDetail({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.equipment,
    this.videoUrl,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String muscleGroup;
  final String? equipment;
  final String? videoUrl;
  final String? imageUrl;
}

RoutineLevel parseRoutineLevel(String? value) {
  return switch (value) {
    'intermediate' => RoutineLevel.intermediate,
    'advanced' => RoutineLevel.advanced,
    _ => RoutineLevel.beginner,
  };
}
