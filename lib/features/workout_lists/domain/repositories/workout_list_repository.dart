import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';

abstract interface class WorkoutListRepository {
  Stream<List<WorkoutList>> watchWorkoutLists(String uid);

  Future<Result<WorkoutList?>> getWorkoutList(String uid, String listId);

  Future<Result<void>> saveWorkoutList(String uid, WorkoutList list);

  Future<Result<void>> deleteWorkoutList(String uid, String listId);

  Future<void> syncPending(String uid);
}
