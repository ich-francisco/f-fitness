import 'package:f_fitness/core/services/local_storage_service.dart';

class TrainingProgressSnapshot {
  const TrainingProgressSnapshot({
    required this.selectedListId,
    required this.completedExerciseIds,
  });

  final String? selectedListId;
  final Set<String> completedExerciseIds;
}

/// Persiste o progresso do treino em andamento no Hive para não perder ao trocar de aba.
class TrainingProgressLocalDatasource {
  TrainingProgressLocalDatasource({required this.storage});

  final LocalStorageService storage;

  String _key(String uid) => 'progress_$uid';

  TrainingProgressSnapshot getProgress(String uid) {
    final raw = storage.trainingProgressBox.get(_key(uid));
    if (raw is! Map) {
      return const TrainingProgressSnapshot(
        selectedListId: null,
        completedExerciseIds: {},
      );
    }
    final completed = (raw['completedExerciseIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toSet();
    return TrainingProgressSnapshot(
      selectedListId: raw['selectedListId'] as String?,
      completedExerciseIds: completed,
    );
  }

  Future<void> saveProgress(
    String uid, {
    required String? selectedListId,
    required Set<String> completedExerciseIds,
  }) {
    return storage.trainingProgressBox.put(_key(uid), {
      'selectedListId': selectedListId,
      'completedExerciseIds': completedExerciseIds.toList(),
    });
  }

  Future<void> clearProgress(String uid) {
    return storage.trainingProgressBox.delete(_key(uid));
  }
}
