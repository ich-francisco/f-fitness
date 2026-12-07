import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';

abstract interface class ExerciseCatalogRepository {
  Future<Result<List<Exercise>>> getExercises({bool forceRefresh = false});
}
