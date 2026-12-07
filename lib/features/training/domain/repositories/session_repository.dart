import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

abstract interface class SessionRepository {
  Stream<List<WorkoutSession>> watchSessions(String uid);

  Future<Result<void>> completeWorkout(String uid, WorkoutSession session);
}
