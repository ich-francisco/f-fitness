import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';

class TrainingState {
  const TrainingState({
    this.selectedListId,
    this.completedExerciseIds = const {},
    this.isSubmitting = false,
    this.errorMessage,
  });

  final String? selectedListId;
  final Set<String> completedExerciseIds;
  final bool isSubmitting;
  final String? errorMessage;

  TrainingState copyWith({
    String? selectedListId,
    bool clearSelectedList = false,
    Set<String>? completedExerciseIds,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrainingState(
      selectedListId:
          clearSelectedList ? null : (selectedListId ?? this.selectedListId),
      completedExerciseIds: completedExerciseIds ?? this.completedExerciseIds,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Gerencia a execução do treino atual (lista selecionada + exercícios concluídos).
class TrainingController extends Notifier<TrainingState> {
  static const _uuid = Uuid();

  @override
  TrainingState build() {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const TrainingState();

    final snapshot =
        ref.read(trainingProgressLocalDatasourceProvider).getProgress(user.uid);
    return TrainingState(
      selectedListId: snapshot.selectedListId,
      completedExerciseIds: snapshot.completedExerciseIds,
    );
  }

  void selectList(String listId) {
    if (state.selectedListId == listId) return;
    state = TrainingState(selectedListId: listId);
    _persist();
  }

  void toggleExercise(String exerciseItemId) {
    final next = Set<String>.from(state.completedExerciseIds);
    if (next.contains(exerciseItemId)) {
      next.remove(exerciseItemId);
    } else {
      next.add(exerciseItemId);
    }
    state = state.copyWith(completedExerciseIds: next, clearError: true);
    _persist();
  }

  Future<void> cancelWorkout() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      await ref
          .read(trainingProgressLocalDatasourceProvider)
          .clearProgress(user.uid);
    }
    state = const TrainingState();
  }

  Future<bool> finishWorkout(WorkoutList list) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(errorMessage: 'Usuário não autenticado.');
      return false;
    }
    if (state.isSubmitting) return false;

    state = state.copyWith(isSubmitting: true, clearError: true);
    final now = DateTime.now();
    final validCompletedIds = list.exercises
        .map((e) => e.id)
        .where((id) => state.completedExerciseIds.contains(id))
        .toList();

    final session = WorkoutSession(
      id: _uuid.v4(),
      listId: list.id,
      listName: list.name,
      colorValue: list.colorValue,
      date: now,
      completedExerciseIds: validCompletedIds,
      totalExercises: list.exercises.length,
      completedAt: now,
    );

    final result = await ref.read(completeWorkoutUseCaseProvider)(
      user.uid,
      session,
    );

    return result.when(
      success: (_) async {
        await ref
            .read(trainingProgressLocalDatasourceProvider)
            .clearProgress(user.uid);
        state = const TrainingState();
        return true;
      },
      error: (failure) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  void _persist() {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    unawaited(
      ref.read(trainingProgressLocalDatasourceProvider).saveProgress(
            user.uid,
            selectedListId: state.selectedListId,
            completedExerciseIds: state.completedExerciseIds,
          ),
    );
  }
}

final trainingControllerProvider =
    NotifierProvider<TrainingController, TrainingState>(
  TrainingController.new,
);
