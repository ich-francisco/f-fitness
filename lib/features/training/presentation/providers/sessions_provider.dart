import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/providers/core_providers.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/training/data/datasources/session_remote_datasource.dart';
import 'package:f_fitness/features/training/data/datasources/training_progress_local_datasource.dart';
import 'package:f_fitness/features/training/data/repositories/session_repository_impl.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/domain/repositories/session_repository.dart';
import 'package:f_fitness/features/training/domain/usecases/complete_workout.dart';
import 'package:f_fitness/features/training/domain/usecases/watch_sessions.dart';

final sessionRemoteDatasourceProvider = Provider<SessionRemoteDatasource>(
  (ref) => SessionRemoteDatasource(firestore: ref.watch(firestoreProvider)),
);

final trainingProgressLocalDatasourceProvider =
    Provider<TrainingProgressLocalDatasource>(
  (ref) =>
      TrainingProgressLocalDatasource(storage: ref.watch(localStorageProvider)),
);

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepositoryImpl(
    remote: ref.watch(sessionRemoteDatasourceProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
});

final watchSessionsUseCaseProvider = Provider<WatchSessions>(
  (ref) => WatchSessions(ref.watch(sessionRepositoryProvider)),
);

final completeWorkoutUseCaseProvider = Provider<CompleteWorkout>(
  (ref) => CompleteWorkout(ref.watch(sessionRepositoryProvider)),
);

/// Stream compartilhado de sessões concluídas (usado em Treinar, Home e Overview).
final sessionsProvider = StreamProvider<List<WorkoutSession>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(watchSessionsUseCaseProvider)(user.uid);
});
