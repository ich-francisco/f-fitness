import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';

class WorkoutListFormState {
  const WorkoutListFormState({
    this.editingId,
    this.createdAt,
    this.order = 0,
    this.name = '',
    this.colorValue = 0xFF2563EB,
    this.exercises = const [],
    this.isSaving = false,
    this.errorMessage,
  });

  final String? editingId;
  final DateTime? createdAt;
  final int order;
  final String name;
  final int colorValue;
  final List<WorkoutExercise> exercises;
  final bool isSaving;
  final String? errorMessage;

  bool get isEditing => editingId != null;

  WorkoutListFormState copyWith({
    String? editingId,
    DateTime? createdAt,
    int? order,
    String? name,
    int? colorValue,
    List<WorkoutExercise>? exercises,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WorkoutListFormState(
      editingId: editingId ?? this.editingId,
      createdAt: createdAt ?? this.createdAt,
      order: order ?? this.order,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      exercises: exercises ?? this.exercises,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Controla criação e edição de uma ficha de treino (Tela 5.1).
class WorkoutListFormController extends Notifier<WorkoutListFormState> {
  static const _uuid = Uuid();

  @override
  WorkoutListFormState build() {
    return WorkoutListFormState(
      colorValue: AppColors.workoutColors.first.toARGB32(),
    );
  }

  void initForCreate({int nextOrder = 0}) {
    state = WorkoutListFormState(
      order: nextOrder,
      colorValue: AppColors.workoutColors.first.toARGB32(),
    );
  }

  void initFromList(WorkoutList list) {
    state = WorkoutListFormState(
      editingId: list.id,
      createdAt: list.createdAt,
      order: list.order,
      name: list.name,
      colorValue: list.colorValue,
      exercises: List<WorkoutExercise>.from(list.exercises),
    );
  }

  void setName(String value) {
    state = state.copyWith(name: value, clearError: true);
  }

  void setColor(int colorValue) {
    state = state.copyWith(colorValue: colorValue, clearError: true);
  }

  void addExercise(
    Exercise exercise, {
    required double loadKg,
    required int sets,
    required int reps,
  }) {
    final nextOrder = state.exercises.length;
    final item = WorkoutExercise(
      id: _uuid.v4(),
      exerciseId: exercise.id,
      name: exercise.name,
      muscleGroup: exercise.muscleGroup,
      muscle: exercise.muscle,
      loadKg: loadKg,
      sets: sets,
      reps: reps,
      order: nextOrder,
    );
    state = state.copyWith(
      exercises: [...state.exercises, item],
      clearError: true,
    );
  }

  void updateExercise(
    String itemId, {
    required double loadKg,
    required int sets,
    required int reps,
  }) {
    final updated = [
      for (final item in state.exercises)
        if (item.id == itemId)
          item.copyWith(loadKg: loadKg, sets: sets, reps: reps)
        else
          item,
    ];
    state = state.copyWith(exercises: updated, clearError: true);
  }

  void removeExercise(String itemId) {
    final remaining = state.exercises.where((e) => e.id != itemId).toList();
    final reindexed = [
      for (var i = 0; i < remaining.length; i++)
        remaining[i].copyWith(order: i),
    ];
    state = state.copyWith(exercises: reindexed, clearError: true);
  }

  void reorderExercises(int oldIndex, int newIndex) {
    final items = List<WorkoutExercise>.from(state.exercises);
    final moved = items.removeAt(oldIndex);
    items.insert(newIndex, moved);
    final reindexed = [
      for (var i = 0; i < items.length; i++) items[i].copyWith(order: i),
    ];
    state = state.copyWith(exercises: reindexed);
  }

  Future<bool> save() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(errorMessage: 'Usuário não autenticado.');
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    final now = DateTime.now();
    final list = WorkoutList(
      id: state.editingId ?? _uuid.v4(),
      name: state.name.trim(),
      colorValue: state.colorValue,
      order: state.order,
      exercises: state.exercises,
      createdAt: state.createdAt ?? now,
      updatedAt: now,
    );

    final result = await ref.read(saveWorkoutListUseCaseProvider)(
      user.uid,
      list,
    );
    return result.when(
      success: (_) {
        state = state.copyWith(isSaving: false);
        return true;
      },
      error: (failure) {
        state = state.copyWith(isSaving: false, errorMessage: failure.message);
        return false;
      },
    );
  }
}

final workoutListFormControllerProvider =
    NotifierProvider<WorkoutListFormController, WorkoutListFormState>(
      WorkoutListFormController.new,
    );
