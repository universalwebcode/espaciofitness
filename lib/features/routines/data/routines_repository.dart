import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/routine_models.dart';

class RoutinesRepository {
  RoutinesRepository(this._client);

  final SupabaseClient _client;

  Future<List<GymRoutineSummary>> fetchGymRoutines(String gymId) async {
    final List<dynamic> rows = await _client
        .from('routines')
        .select(
          'id, gym_id, title, description, level, goal, estimated_minutes, created_at, routine_exercises(id)',
        )
        .eq('gym_id', gymId)
        .eq('is_gym_routine', true)
        .eq('is_published', true)
        .order('created_at', ascending: false);

    return rows.map((dynamic row) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
      final List<dynamic> exercises =
          map['routine_exercises'] as List<dynamic>? ?? const <dynamic>[];
      return GymRoutineSummary(
        id: map['id'] as String,
        gymId: map['gym_id'] as String,
        title: map['title'] as String,
        description: map['description'] as String?,
        level: parseRoutineLevel(map['level'] as String?),
        goal: map['goal'] as String?,
        estimatedMinutes: map['estimated_minutes'] as int?,
        exerciseCount: exercises.length,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
    }).toList();
  }

  Future<RoutineDetail> fetchRoutine({
    required String gymId,
    required String routineId,
  }) async {
    final Map<String, dynamic>? row = await _client
        .from('routines')
        .select(
          'id, gym_id, title, description, level, goal, estimated_minutes, is_gym_routine, owner_user_id, routine_exercises(id, exercise_id, position, sets, reps, rest_seconds, notes, exercises(name, muscle_group, equipment))',
        )
        .eq('id', routineId)
        .eq('gym_id', gymId)
        .maybeSingle();

    if (row == null) {
      throw const RoutinesException('No encontramos esa rutina en tu gimnasio.');
    }

    final List<dynamic> rawExercises =
        row['routine_exercises'] as List<dynamic>? ?? const <dynamic>[];
    final List<RoutineExerciseItem> exercises = rawExercises.map((dynamic item) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(item as Map);
      final Map<String, dynamic> exercise = Map<String, dynamic>.from(
        (map['exercises'] as Map?) ?? <String, dynamic>{},
      );
      return RoutineExerciseItem(
        id: map['id'] as String,
        exerciseId: map['exercise_id'] as String,
        name: exercise['name'] as String? ?? '',
        position: map['position'] as int,
        sets: map['sets'] as int,
        reps: map['reps'] as int,
        restSeconds: map['rest_seconds'] as int,
        notes: map['notes'] as String?,
        muscleGroup: exercise['muscle_group'] as String?,
        equipment: exercise['equipment'] as String?,
      );
    }).toList()
      ..sort(
        (RoutineExerciseItem a, RoutineExerciseItem b) =>
            a.position.compareTo(b.position),
      );

    return RoutineDetail(
      id: row['id'] as String,
      gymId: row['gym_id'] as String,
      title: row['title'] as String,
      description: row['description'] as String?,
      level: parseRoutineLevel(row['level'] as String?),
      goal: row['goal'] as String?,
      estimatedMinutes: row['estimated_minutes'] as int?,
      isGymRoutine: row['is_gym_routine'] as bool? ?? false,
      ownerUserId: row['owner_user_id'] as String?,
      exercises: exercises,
    );
  }

  Future<ExerciseDetail> fetchExercise(String exerciseId) async {
    final Map<String, dynamic>? row = await _client
        .from('exercises')
        .select('id, name, muscle_group, equipment, video_url, image_url')
        .eq('id', exerciseId)
        .maybeSingle();
    if (row == null) {
      throw const RoutinesException('No encontramos ese ejercicio.');
    }
    return ExerciseDetail(
      id: row['id'] as String,
      name: row['name'] as String,
      muscleGroup: row['muscle_group'] as String,
      equipment: row['equipment'] as String?,
      videoUrl: row['video_url'] as String?,
      imageUrl: row['image_url'] as String?,
    );
  }

  Future<String> copyAsPersonal({
    required RoutineDetail source,
    required String userId,
  }) async {
    final Map<String, dynamic> created = await _client
        .from('routines')
        .insert(<String, dynamic>{
          'gym_id': source.gymId,
          'owner_user_id': userId,
          'title': source.title,
          'description': source.description,
          'level': source.level.name,
          'goal': source.goal,
          'estimated_minutes': source.estimatedMinutes,
          'is_published': false,
          'is_gym_routine': false,
        })
        .select('id')
        .single();

    final String newId = created['id'] as String;
    if (source.exercises.isNotEmpty) {
      await _client.from('routine_exercises').insert(
        source.exercises
            .map(
              (RoutineExerciseItem item) => <String, dynamic>{
                'routine_id': newId,
                'exercise_id': item.exerciseId,
                'position': item.position,
                'sets': item.sets,
                'reps': item.reps,
                'rest_seconds': item.restSeconds,
                'notes': item.notes,
              },
            )
            .toList(),
      );
    }
    return newId;
  }

  Future<void> startWorkout({
    required RoutineDetail routine,
    required String userId,
  }) async {
    await _client.from('workout_logs').insert(<String, dynamic>{
      'gym_id': routine.gymId,
      'user_id': userId,
      'routine_id': routine.id,
      'title': routine.title,
    });
  }

  Future<void> updatePersonalRoutine({
    required String routineId,
    required String title,
    required String? description,
    required List<RoutineExerciseItem> exercises,
  }) async {
    await _client
        .from('routines')
        .update(<String, dynamic>{
          'title': title.trim(),
          'description': description?.trim(),
        })
        .eq('id', routineId);

    for (final RoutineExerciseItem item in exercises) {
      await _client
          .from('routine_exercises')
          .update(<String, dynamic>{
            'sets': item.sets,
            'reps': item.reps,
            'rest_seconds': item.restSeconds,
            'notes': item.notes,
          })
          .eq('id', item.id);
    }
  }

  Future<RoutineLevelValue> fetchTrainingLevel(String userId) async {
    final Map<String, dynamic>? row = await _client
        .from('profiles')
        .select('training_level')
        .eq('user_id', userId)
        .maybeSingle();
    return RoutineLevelValue(row?['training_level'] as String?);
  }

  Future<void> saveTrainingLevel({
    required String userId,
    required String? level,
  }) async {
    await _client
        .from('profiles')
        .update(<String, dynamic>{'training_level': level})
        .eq('user_id', userId);
  }
}

class RoutineLevelValue {
  const RoutineLevelValue(this.raw);
  final String? raw;
}

class RoutinesException implements Exception {
  const RoutinesException(this.message);
  final String message;

  @override
  String toString() => message;
}
