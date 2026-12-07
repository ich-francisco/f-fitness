import 'package:f_fitness/core/services/local_storage_service.dart';
import 'package:f_fitness/features/workout_lists/data/models/exercise_model.dart';

/// Cache local do catálogo de exercícios no Hive para busca instantânea e offline.
class ExerciseLocalDatasource {
  ExerciseLocalDatasource({required this.storage});

  static const String _itemsKey = 'catalog_items';
  static const String _updatedAtKey = 'catalog_updated_at';

  final LocalStorageService storage;

  List<ExerciseModel> getCached() {
    final raw = storage.exerciseBox.get(_itemsKey);
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(ExerciseModel.fromMap)
        .toList();
  }

  DateTime? getLastUpdatedAt() {
    final raw = storage.exerciseBox.get(_updatedAtKey);
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  bool isFresh({Duration maxAge = const Duration(hours: 24)}) {
    final last = getLastUpdatedAt();
    if (last == null) return false;
    return DateTime.now().difference(last) < maxAge;
  }

  Future<void> saveAll(List<ExerciseModel> items) async {
    await storage.exerciseBox.put(
      _itemsKey,
      items.map((e) => e.toMap()).toList(),
    );
    await storage.exerciseBox.put(
      _updatedAtKey,
      DateTime.now().toIso8601String(),
    );
  }
}
