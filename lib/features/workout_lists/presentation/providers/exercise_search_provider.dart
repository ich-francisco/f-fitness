import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/search_exercises.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';

final searchExercisesUseCaseProvider = Provider<SearchExercises>(
  (_) => const SearchExercises(),
);

class ExerciseSearchFilter {
  const ExerciseSearchFilter({this.query = '', this.muscleGroup});

  final String query;
  final String? muscleGroup;

  ExerciseSearchFilter copyWith({
    String? query,
    String? muscleGroup,
    bool clearMuscleGroup = false,
  }) {
    return ExerciseSearchFilter(
      query: query ?? this.query,
      muscleGroup: clearMuscleGroup ? null : (muscleGroup ?? this.muscleGroup),
    );
  }
}

class ExerciseSearchFilterNotifier extends Notifier<ExerciseSearchFilter> {
  @override
  ExerciseSearchFilter build() => const ExerciseSearchFilter();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void setMuscleGroup(String? group) {
    if (group == state.muscleGroup || group == null) {
      state = state.copyWith(clearMuscleGroup: true);
    } else {
      state = state.copyWith(muscleGroup: group);
    }
  }

  void reset() {
    state = const ExerciseSearchFilter();
  }
}

final exerciseSearchFilterProvider =
    NotifierProvider<ExerciseSearchFilterNotifier, ExerciseSearchFilter>(
  ExerciseSearchFilterNotifier.new,
);

/// Lista de grupos musculares disponíveis no catálogo.
final muscleGroupsProvider = Provider<List<String>>((ref) {
  final catalog = ref.watch(exerciseCatalogProvider).asData?.value ?? const [];
  final groups = catalog.map((e) => e.muscleGroup).where((g) => g.isNotEmpty).toSet().toList();
  groups.sort();
  return groups;
});

/// Exercícios filtrados pelo texto e grupo muscular selecionado.
final filteredExercisesProvider = Provider<AsyncValue<List<Exercise>>>((ref) {
  final catalogAsync = ref.watch(exerciseCatalogProvider);
  final filter = ref.watch(exerciseSearchFilterProvider);
  final search = ref.watch(searchExercisesUseCaseProvider);

  return catalogAsync.whenData(
    (catalog) => search(
      catalog,
      query: filter.query,
      muscleGroup: filter.muscleGroup,
    ),
  );
});
