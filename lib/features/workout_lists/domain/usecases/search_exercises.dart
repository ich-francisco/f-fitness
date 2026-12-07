import 'package:f_fitness/core/utils/date_utils.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';

/// Filtra exercícios por nome, grupo muscular ou músculo alvo sem acento.
class SearchExercises {
  const SearchExercises();

  List<Exercise> call(
    List<Exercise> catalog, {
    String query = '',
    String? muscleGroup,
  }) {
    final normalizedQuery = AppDateUtils.normalizeSearch(query);

    return catalog.where((exercise) {
      if (muscleGroup != null &&
          muscleGroup.isNotEmpty &&
          exercise.muscleGroup != muscleGroup) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;

      final name = AppDateUtils.normalizeSearch(exercise.name);
      final group = AppDateUtils.normalizeSearch(exercise.muscleGroup);
      final muscle = AppDateUtils.normalizeSearch(exercise.muscle);

      return name.contains(normalizedQuery) ||
          group.contains(normalizedQuery) ||
          muscle.contains(normalizedQuery);
    }).toList();
  }
}
