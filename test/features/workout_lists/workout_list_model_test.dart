import 'package:f_fitness/features/workout_lists/data/models/workout_list_model.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WorkoutListModel serializa e desserializa via Map mantendo ordem', () {
    final createdAt = DateTime(2026, 11, 16, 10);
    final updatedAt = DateTime(2026, 11, 16, 11);

    final model = WorkoutListModel(
      id: 'list-1',
      name: 'Treino Push',
      colorValue: 0xFF2563EB,
      order: 0,
      createdAt: createdAt,
      updatedAt: updatedAt,
      exercises: const [
        WorkoutExercise(
          id: 'ex-2',
          exerciseId: 'elevacao-lateral',
          name: 'Elevação Lateral',
          muscleGroup: 'Ombro',
          muscle: 'Deltoide Lateral',
          loadKg: 10,
          sets: 4,
          reps: 12,
          order: 1,
        ),
        WorkoutExercise(
          id: 'ex-1',
          exerciseId: 'supino-reto',
          name: 'Supino Reto',
          muscleGroup: 'Peito',
          muscle: 'Peitoral Maior',
          loadKg: 40,
          sets: 4,
          reps: 10,
          order: 0,
        ),
      ],
    );

    final restored = WorkoutListModel.fromMap(model.toMap());
    expect(restored.id, 'list-1');
    expect(restored.name, 'Treino Push');
    expect(restored.exercises.length, 2);
    expect(restored.exercises.first.id, 'ex-1');
    expect(restored.exercises.last.loadKg, 10);
  });
}
