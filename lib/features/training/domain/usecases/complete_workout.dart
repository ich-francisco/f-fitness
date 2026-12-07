import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/domain/repositories/session_repository.dart';

class CompleteWorkout {
  const CompleteWorkout(this._repository);
  final SessionRepository _repository;

  Future<Result<void>> call(String uid, WorkoutSession session) =>
      _repository.completeWorkout(uid, session);
}
