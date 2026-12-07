import 'package:equatable/equatable.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';

/// Ficha/Lista de treino criada pelo aluno (ex.: "Treino A", "Treino Push").
class WorkoutList extends Equatable {
  const WorkoutList({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.order,
    required this.exercises,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final int order;
  final List<WorkoutExercise> exercises;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkoutList copyWith({
    String? id,
    String? name,
    int? colorValue,
    int? order,
    List<WorkoutExercise>? exercises,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkoutList(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      order: order ?? this.order,
      exercises: exercises ?? this.exercises,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        colorValue,
        order,
        exercises,
        createdAt,
        updatedAt,
      ];
}
