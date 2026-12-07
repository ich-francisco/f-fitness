import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/domain/repositories/session_repository.dart';

class WatchSessions {
  const WatchSessions(this._repository);
  final SessionRepository _repository;

  Stream<List<WorkoutSession>> call(String uid) =>
      _repository.watchSessions(uid);
}
