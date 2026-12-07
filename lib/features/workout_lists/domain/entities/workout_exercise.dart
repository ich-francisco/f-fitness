import 'package:equatable/equatable.dart';

/// Exercício configurado dentro de uma ficha de treino (carga, séries e repetições).
class WorkoutExercise extends Equatable {
  const WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.muscle,
    required this.loadKg,
    required this.sets,
    required this.reps,
    required this.order,
  });

  final String id;
  final String exerciseId;
  final String name;
  final String muscleGroup;
  final String muscle;
  final double loadKg;
  final int sets;
  final int reps;
  final int order;

  WorkoutExercise copyWith({
    String? id,
    String? exerciseId,
    String? name,
    String? muscleGroup,
    String? muscle,
    double? loadKg,
    int? sets,
    int? reps,
    int? order,
  }) {
    return WorkoutExercise(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      muscle: muscle ?? this.muscle,
      loadKg: loadKg ?? this.loadKg,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [
        id,
        exerciseId,
        name,
        muscleGroup,
        muscle,
        loadKg,
        sets,
        reps,
        order,
      ];
}
