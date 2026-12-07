import 'package:f_fitness/core/errors/failure.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/exercise_local_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/exercise_remote_datasource.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/exercise_catalog_repository.dart';

class ExerciseCatalogRepositoryImpl implements ExerciseCatalogRepository {
  ExerciseCatalogRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final ExerciseRemoteDatasource remote;
  final ExerciseLocalDatasource local;

  @override
  Future<Result<List<Exercise>>> getExercises({bool forceRefresh = false}) async {
    final cached = local.getCached();
    if (!forceRefresh && cached.isNotEmpty && local.isFresh()) {
      return Success(cached);
    }

    try {
      final fetched = await remote.fetchAll();
      if (fetched.isNotEmpty) {
        await local.saveAll(fetched);
        return Success(fetched);
      }
      if (cached.isNotEmpty) return Success(cached);
      return const Success(<Exercise>[]);
    } catch (_) {
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return const Error(
        NetworkFailure(
          'Não foi possível carregar o catálogo de exercícios. Verifique sua conexão.',
        ),
      );
    }
  }
}
