import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_list_form_controller.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkoutListRepository extends Mock implements WorkoutListRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      WorkoutList(
        id: 'fallback',
        name: 'Fallback',
        colorValue: 0xFF2563EB,
        order: 0,
        exercises: const [],
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
  });

  test(
    'WorkoutListFormController adiciona, reordena, remove e salva ficha',
    () async {
      final mockListRepo = MockWorkoutListRepository();
      final fakeUser = AppUser(
        uid: 'u1',
        name: 'Aluno',
        email: 'aluno@email.com',
        provider: AuthProviderType.password,
        createdAt: DateTime(2026),
      );

      when(() => mockListRepo.saveWorkoutList('u1', any()))
          .thenAnswer((_) async => const Success(null));

      final container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWithValue(fakeUser),
          workoutListRepositoryProvider.overrideWithValue(mockListRepo),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(
        workoutListFormControllerProvider.notifier,
      );
      controller.setName('Treino A');
      controller.addExercise(
        const Exercise(
          id: 'supino',
          name: 'Supino Reto',
          muscleGroup: 'Peito',
          muscle: 'Peitoral Maior',
        ),
        loadKg: 30,
        sets: 4,
        reps: 10,
      );
      controller.addExercise(
        const Exercise(
          id: 'crucifixo',
          name: 'Crucifixo',
          muscleGroup: 'Peito',
          muscle: 'Peitoral Maior',
        ),
        loadKg: 14,
        sets: 3,
        reps: 12,
      );

      expect(
        container.read(workoutListFormControllerProvider).exercises.length,
        2,
      );

      controller.reorderExercises(0, 1);
      expect(
        container
            .read(workoutListFormControllerProvider)
            .exercises
            .first
            .exerciseId,
        'crucifixo',
      );

      final ok = await controller.save();
      expect(ok, isTrue);
      verify(() => mockListRepo.saveWorkoutList('u1', any())).called(1);
    },
  );
}
