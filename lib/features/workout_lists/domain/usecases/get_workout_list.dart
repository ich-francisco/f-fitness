import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';

class GetWorkoutList {
  const GetWorkoutList(this._repository);
  final WorkoutListRepository _repository;

  Future<Result<WorkoutList?>> call(String uid, String listId) =>
      _repository.getWorkoutList(uid, listId);
}
