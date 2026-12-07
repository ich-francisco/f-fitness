import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';

class WatchWorkoutLists {
  const WatchWorkoutLists(this._repository);
  final WorkoutListRepository _repository;

  Stream<List<WorkoutList>> call(String uid) =>
      _repository.watchWorkoutLists(uid);
}
