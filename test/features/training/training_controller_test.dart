import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/training/data/datasources/training_progress_local_datasource.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/domain/repositories/session_repository.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';
import 'package:f_fitness/features/training/presentation/providers/training_controller.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSessionRepository extends Mock implements SessionRepository {}

class MockTrainingProgressLocalDatasource extends Mock
    implements TrainingProgressLocalDatasource {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      WorkoutSession(
        id: 's1',
        listId: 'l1',
        listName: 'Treino A',
        colorValue: 0xFF2563EB,
        date: DateTime(2026),
        completedExerciseIds: const [],
        totalExercises: 1,
        completedAt: DateTime(2026),
      ),
    );
  });

  test('TrainingController seleciona ficha, marca exercícios e conclui treino',
      () async {
    final mockRepo = MockSessionRepository();
    final mockProgress = MockTrainingProgressLocalDatasource();
    final fakeUser = AppUser(
      uid: 'u1',
      name: 'Aluno',
      email: 'aluno@email.com',
      provider: AuthProviderType.password,
      createdAt: DateTime(2026),
    );

    when(() => mockProgress.getProgress('u1')).thenReturn(
      const TrainingProgressSnapshot(
        selectedListId: null,
        completedExerciseIds: {},
      ),
    );
    when(
      () => mockProgress.saveProgress(
        'u1',
        selectedListId: any(named: 'selectedListId'),
        completedExerciseIds: any(named: 'completedExerciseIds'),
      ),
    ).thenAnswer((_) async {});
    when(() => mockProgress.clearProgress('u1')).thenAnswer((_) async {});
    when(() => mockRepo.completeWorkout('u1', any()))
        .thenAnswer((_) async => const Success(null));

    final container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWithValue(fakeUser),
        sessionRepositoryProvider.overrideWithValue(mockRepo),
        trainingProgressLocalDatasourceProvider.overrideWithValue(mockProgress),
      ],
    );
    addTearDown(container.dispose);

    final list = WorkoutList(
      id: 'list-a',
      name: 'Treino A',
      colorValue: 0xFF2563EB,
      order: 0,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      exercises: const [
        WorkoutExercise(
          id: 'item-1',
          exerciseId: 'supino',
          name: 'Supino Reto',
          muscleGroup: 'Peito',
          muscle: 'Peitoral Maior',
          loadKg: 40,
          sets: 4,
          reps: 10,
          order: 0,
        ),
      ],
    );

    final controller = container.read(trainingControllerProvider.notifier);
    controller.selectList(list.id);
    controller.toggleExercise('item-1');

    expect(
      container.read(trainingControllerProvider).completedExerciseIds,
      {'item-1'},
    );

    final ok = await controller.finishWorkout(list);
    expect(ok, isTrue);
    expect(container.read(trainingControllerProvider).selectedListId, isNull);
    verify(() => mockRepo.completeWorkout('u1', any())).called(1);
    verify(() => mockProgress.clearProgress('u1')).called(1);

    // Testa cancelamento do treino
    controller.selectList(list.id);
    controller.toggleExercise('item-1');
    await controller.cancelWorkout();
    expect(container.read(trainingControllerProvider).selectedListId, isNull);
    expect(
      container.read(trainingControllerProvider).completedExerciseIds,
      isEmpty,
    );
  });
}
