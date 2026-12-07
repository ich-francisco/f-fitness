import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';

class DeleteWorkoutList {
  const DeleteWorkoutList(this._repository);
  final WorkoutListRepository _repository;

  Future<Result<void>> call(String uid, String listId) =>
      _repository.deleteWorkoutList(uid, listId);
}
