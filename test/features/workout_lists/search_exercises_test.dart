import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/search_exercises.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const search = SearchExercises();
  const catalog = [
    Exercise(
      id: 'elevacao-lateral',
      name: 'Elevação Lateral com Halteres',
      muscleGroup: 'Ombro',
      muscle: 'Deltoide Lateral',
    ),
    Exercise(
      id: 'supino-reto',
      name: 'Supino Reto com Barra',
      muscleGroup: 'Peito',
      muscle: 'Peitoral Maior',
    ),
    Exercise(
      id: 'rosca-direta',
      name: 'Rosca Direta com Barra',
      muscleGroup: 'Bíceps',
      muscle: 'Bíceps Braquial',
    ),
  ];

  test('SearchExercises busca por nome ignorando acentos e caixa', () {
    final result = search(catalog, query: 'elevacao');
    expect(result.length, 1);
    expect(result.first.id, 'elevacao-lateral');
  });

  test('SearchExercises filtra por grupo muscular e texto juntos', () {
    final result = search(catalog, query: 'barra', muscleGroup: 'Peito');
    expect(result.length, 1);
    expect(result.first.id, 'supino-reto');
  });
}
