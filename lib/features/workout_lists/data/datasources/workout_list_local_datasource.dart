import 'package:f_fitness/core/services/local_storage_service.dart';
import 'package:f_fitness/features/workout_lists/data/models/workout_list_model.dart';

/// Cache offline das fichas de treino no Hive, isolado por `uid`.
class WorkoutListLocalDatasource {
  WorkoutListLocalDatasource({required this.storage});

  final LocalStorageService storage;

  String _key(String uid) => 'lists_$uid';

  List<WorkoutListModel> getLists(String uid) {
    final raw = storage.workoutListsBox.get(_key(uid));
    if (raw is! List) return const [];
    final items = raw
        .whereType<Map<dynamic, dynamic>>()
        .map(WorkoutListModel.fromMap)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  WorkoutListModel? getList(String uid, String listId) {
    for (final list in getLists(uid)) {
      if (list.id == listId) return list;
    }
    return null;
  }

  Future<void> saveAll(String uid, List<WorkoutListModel> lists) async {
    await storage.workoutListsBox.put(
      _key(uid),
      lists.map((e) => e.toMap()).toList(),
    );
  }

  Future<void> upsertList(String uid, WorkoutListModel list) async {
    final current = getLists(uid).toList();
    final idx = current.indexWhere((e) => e.id == list.id);
    if (idx >= 0) {
      current[idx] = list;
    } else {
      current.add(list);
    }
    await saveAll(uid, current);
  }

  Future<void> deleteList(String uid, String listId) async {
    final current = getLists(uid).where((e) => e.id != listId).toList();
    await saveAll(uid, current);
  }
}
