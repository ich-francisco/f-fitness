import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/providers/core_providers.dart';
import 'package:f_fitness/core/services/sync_queue_service.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/exercise_local_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/exercise_remote_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/workout_list_local_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/workout_list_remote_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/repositories/exercise_catalog_repository_impl.dart';
import 'package:f_fitness/features/workout_lists/data/repositories/workout_list_repository_impl.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/exercise_catalog_repository.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/delete_workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/get_workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/save_workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/usecases/watch_workout_lists.dart';

final syncQueueServiceProvider = Provider<SyncQueueService>((ref) {
  return SyncQueueService(ref.watch(localStorageProvider));
});

final exerciseLocalDatasourceProvider = Provider<ExerciseLocalDatasource>(
  (ref) => ExerciseLocalDatasource(storage: ref.watch(localStorageProvider)),
);

final exerciseRemoteDatasourceProvider = Provider<ExerciseRemoteDatasource>(
  (ref) => ExerciseRemoteDatasource(firestore: ref.watch(firestoreProvider)),
);

final exerciseCatalogRepositoryProvider = Provider<ExerciseCatalogRepository>(
  (ref) => ExerciseCatalogRepositoryImpl(
    remote: ref.watch(exerciseRemoteDatasourceProvider),
    local: ref.watch(exerciseLocalDatasourceProvider),
  ),
);

final workoutListLocalDatasourceProvider = Provider<WorkoutListLocalDatasource>(
  (ref) => WorkoutListLocalDatasource(storage: ref.watch(localStorageProvider)),
);

final workoutListRemoteDatasourceProvider =
    Provider<WorkoutListRemoteDatasource>(
  (ref) => WorkoutListRemoteDatasource(firestore: ref.watch(firestoreProvider)),
);

final workoutListRepositoryProvider = Provider<WorkoutListRepository>((ref) {
  return WorkoutListRepositoryImpl(
    remote: ref.watch(workoutListRemoteDatasourceProvider),
    local: ref.watch(workoutListLocalDatasourceProvider),
    syncQueue: ref.watch(syncQueueServiceProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
});

final watchWorkoutListsUseCaseProvider = Provider<WatchWorkoutLists>(
  (ref) => WatchWorkoutLists(ref.watch(workoutListRepositoryProvider)),
);

final getWorkoutListUseCaseProvider = Provider<GetWorkoutList>(
  (ref) => GetWorkoutList(ref.watch(workoutListRepositoryProvider)),
);

final saveWorkoutListUseCaseProvider = Provider<SaveWorkoutList>(
  (ref) => SaveWorkoutList(ref.watch(workoutListRepositoryProvider)),
);

final deleteWorkoutListUseCaseProvider = Provider<DeleteWorkoutList>(
  (ref) => DeleteWorkoutList(ref.watch(workoutListRepositoryProvider)),
);

/// Stream com as fichas de treino do usuário autenticado (emite do Hive primeiro).
final workoutListsProvider = StreamProvider<List<WorkoutList>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(watchWorkoutListsUseCaseProvider)(user.uid);
});

/// Busca uma ficha específica pelo id (usada na Tela 5.2 e na edição 5.1).
final workoutListDetailProvider =
    FutureProvider.family<WorkoutList?, String>((ref, listId) async {
  final lists = ref.watch(workoutListsProvider).asData?.value;
  if (lists != null) {
    for (final list in lists) {
      if (list.id == listId) return list;
    }
  }
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final result = await ref.read(getWorkoutListUseCaseProvider)(user.uid, listId);
  return result.when(success: (l) => l, error: (_) => null);
});

/// Catálogo completo de exercícios (cache local + Firestore).
final exerciseCatalogProvider = FutureProvider<List<Exercise>>((ref) async {
  final result = await ref.read(exerciseCatalogRepositoryProvider).getExercises();
  return result.when(
    success: (items) => items,
    error: (failure) => throw Exception(failure.message),
  );
});
