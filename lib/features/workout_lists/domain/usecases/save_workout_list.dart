import 'package:f_fitness/core/errors/failure.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';

class SaveWorkoutList {
  const SaveWorkoutList(this._repository);
  final WorkoutListRepository _repository;

  static const int maxNameLength = 60;
  static const int maxExercisesCount = 25;

  Future<Result<void>> call(String uid, WorkoutList list) async {
    final trimmedName = list.name.trim();
    if (trimmedName.isEmpty) {
      return const Error(
        ValidationFailure('Digite um nome para a ficha de treino.'),
      );
    }
    if (trimmedName.length > maxNameLength) {
      return const Error(
        ValidationFailure('O nome da ficha deve ter no máximo 60 caracteres.'),
      );
    }
    if (list.exercises.isEmpty) {
      return const Error(
        ValidationFailure('Adicione pelo menos um exercício à ficha.'),
      );
    }
    if (list.exercises.length > maxExercisesCount) {
      return const Error(
        ValidationFailure('A ficha pode ter no máximo 25 exercícios.'),
      );
    }
    return _repository.saveWorkoutList(uid, list);
  }
}
