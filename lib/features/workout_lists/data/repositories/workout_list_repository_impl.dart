import 'dart:async';

import 'package:f_fitness/core/errors/failure.dart';
import 'package:f_fitness/core/services/connectivity_service.dart';
import 'package:f_fitness/core/services/sync_queue_service.dart';
import 'package:f_fitness/core/utils/result.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/workout_list_local_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/datasources/workout_list_remote_datasource.dart';
import 'package:f_fitness/features/workout_lists/data/models/workout_list_model.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/domain/repositories/workout_list_repository.dart';

/// Repositório offline-first: lê sempre do Hive primeiro e mantém sincronia com Firestore.
class WorkoutListRepositoryImpl implements WorkoutListRepository {
  WorkoutListRepositoryImpl({
    required this.remote,
    required this.local,
    required this.syncQueue,
    required this.connectivity,
  });

  final WorkoutListRemoteDatasource remote;
  final WorkoutListLocalDatasource local;
  final SyncQueueService syncQueue;
  final ConnectivityService connectivity;

  @override
  Stream<List<WorkoutList>> watchWorkoutLists(String uid) {
    final controller = StreamController<List<WorkoutList>>();
    StreamSubscription<List<WorkoutListModel>>? remoteSub;
    StreamSubscription<bool>? connSub;

    // Emite imediatamente o cache local (funciona instantaneamente mesmo offline).
    controller.add(local.getLists(uid));

    // Sincroniza pendências se estiver online e quando a internet voltar.
    unawaited(syncPending(uid));
    connSub = connectivity.onlineStream.listen((online) {
      if (online) unawaited(syncPending(uid));
    });

    remoteSub = remote.watchLists(uid).listen(
      (remoteLists) async {
        // Preserva alterações locais pendentes de envio antes de sobrescrever o cache.
        final pendingIds =
            syncQueue.getPendingForUser(uid).map((e) => e.entityId).toSet();
        if (pendingIds.isEmpty) {
          await local.saveAll(uid, remoteLists);
          if (!controller.isClosed) controller.add(remoteLists);
        } else {
          final merged = <WorkoutListModel>[];
          final localMap = {
            for (final item in local.getLists(uid)) item.id: item,
          };
          for (final item in remoteLists) {
            if (pendingIds.contains(item.id)) {
              final localVersion = localMap[item.id];
              if (localVersion != null) merged.add(localVersion);
            } else {
              merged.add(item);
            }
          }
          for (final localItem in localMap.values) {
            if (pendingIds.contains(localItem.id) &&
                !merged.any((m) => m.id == localItem.id)) {
              merged.add(localItem);
            }
          }
          merged.sort((a, b) => a.order.compareTo(b.order));
          await local.saveAll(uid, merged);
          if (!controller.isClosed) controller.add(merged);
        }
      },
      onError: (_) {
        // Em falha de rede, mantém os dados do Hive sem quebrar o stream da UI.
      },
    );

    controller.onCancel = () async {
      await remoteSub?.cancel();
      await connSub?.cancel();
      await controller.close();
    };

    return controller.stream;
  }

  @override
  Future<Result<WorkoutList?>> getWorkoutList(String uid, String listId) async {
    try {
      final cached = local.getList(uid, listId);
      if (cached != null) return Success(cached);

      final remoteList = await remote.getList(uid, listId);
      if (remoteList != null) {
        await local.upsertList(uid, remoteList);
      }
      return Success(remoteList);
    } catch (_) {
      final cached = local.getList(uid, listId);
      if (cached != null) return Success(cached);
      return const Error(CacheFailure());
    }
  }

  @override
  Future<Result<void>> saveWorkoutList(String uid, WorkoutList list) async {
    final model = WorkoutListModel.fromEntity(list);
    try {
      await local.upsertList(uid, model);
      final online = await connectivity.isOnline;
      if (online) {
        try {
          await remote.saveList(uid, model);
          await syncQueue.remove(uid, model.id);
        } catch (_) {
          await _enqueueSave(uid, model);
        }
      } else {
        await _enqueueSave(uid, model);
      }
      return const Success(null);
    } catch (_) {
      return const Error(CacheFailure());
    }
  }

  @override
  Future<Result<void>> deleteWorkoutList(String uid, String listId) async {
    try {
      await local.deleteList(uid, listId);
      final online = await connectivity.isOnline;
      if (online) {
        try {
          await remote.deleteList(uid, listId);
          await syncQueue.remove(uid, listId);
        } catch (_) {
          await _enqueueDelete(uid, listId);
        }
      } else {
        await _enqueueDelete(uid, listId);
      }
      return const Success(null);
    } catch (_) {
      return const Error(CacheFailure());
    }
  }

  @override
  Future<void> syncPending(String uid) async {
    final online = await connectivity.isOnline;
    if (!online) return;

    final ops = syncQueue.getPendingForUser(uid);
    for (final op in ops) {
      try {
        if (op.type == 'save_list' && op.payload != null) {
          final model = WorkoutListModel.fromMap(op.payload!);
          await remote.saveList(uid, model);
          await syncQueue.remove(uid, op.entityId);
        } else if (op.type == 'delete_list') {
          await remote.deleteList(uid, op.entityId);
          await syncQueue.remove(uid, op.entityId);
        }
      } catch (_) {
        // Mantém na fila para a próxima tentativa.
      }
    }
  }

  Future<void> _enqueueSave(String uid, WorkoutListModel model) {
    return syncQueue.enqueue(
      PendingOp(
        id: '${model.id}_save',
        uid: uid,
        type: 'save_list',
        entityId: model.id,
        createdAt: DateTime.now(),
        payload: model.toMap(),
      ),
    );
  }

  Future<void> _enqueueDelete(String uid, String listId) {
    return syncQueue.enqueue(
      PendingOp(
        id: '${listId}_delete',
        uid: uid,
        type: 'delete_list',
        entityId: listId,
        createdAt: DateTime.now(),
      ),
    );
  }
}
