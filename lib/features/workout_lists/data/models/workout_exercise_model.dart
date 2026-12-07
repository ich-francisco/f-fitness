import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';

class WorkoutExerciseModel extends WorkoutExercise {
  const WorkoutExerciseModel({
    required super.id,
    required super.exerciseId,
    required super.name,
    required super.muscleGroup,
    required super.muscle,
    required super.loadKg,
    required super.sets,
    required super.reps,
    required super.order,
  });

  factory WorkoutExerciseModel.fromEntity(WorkoutExercise entity) {
    return WorkoutExerciseModel(
      id: entity.id,
      exerciseId: entity.exerciseId,
      name: entity.name,
      muscleGroup: entity.muscleGroup,
      muscle: entity.muscle,
      loadKg: entity.loadKg,
      sets: entity.sets,
      reps: entity.reps,
      order: entity.order,
    );
  }

  factory WorkoutExerciseModel.fromMap(Map<dynamic, dynamic> map) {
    return WorkoutExerciseModel(
      id: map['id'] as String? ?? '',
      exerciseId: map['exerciseId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      muscleGroup: map['muscleGroup'] as String? ?? '',
      muscle: map['muscle'] as String? ?? '',
      loadKg: (map['loadKg'] as num?)?.toDouble() ?? 0.0,
      sets: (map['sets'] as num?)?.toInt() ?? 3,
      reps: (map['reps'] as num?)?.toInt() ?? 10,
      order: (map['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'name': name,
      'muscleGroup': muscleGroup,
      'muscle': muscle,
      'loadKg': loadKg,
      'sets': sets,
      'reps': reps,
      'order': order,
    };
  }
}
