import 'package:f_fitness/core/services/local_storage_service.dart';

/// Operação pendente de sincronização com o Firestore quando o app estava offline.
class PendingOp {
  const PendingOp({
    required this.id,
    required this.uid,
    required this.type,
    required this.entityId,
    required this.createdAt,
    this.payload,
  });

  factory PendingOp.fromMap(Map<dynamic, dynamic> map) {
    return PendingOp(
      id: map['id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      type: map['type'] as String? ?? '',
      entityId: map['entityId'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      payload: map['payload'] is Map
          ? Map<String, dynamic>.from(map['payload'] as Map)
          : null,
    );
  }

  final String id;
  final String uid;
  final String type; // 'save_list' | 'delete_list'
  final String entityId;
  final DateTime createdAt;
  final Map<String, dynamic>? payload;

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'type': type,
        'entityId': entityId,
        'createdAt': createdAt.toIso8601String(),
        'payload': payload,
      };
}

/// Gerencia a fila local de operações pendentes no Hive.
class SyncQueueService {
  SyncQueueService(this._storage);

  final LocalStorageService _storage;

  Future<void> enqueue(PendingOp op) async {
    // Usa entityId + uid como chave para substituir alterações repetidas do mesmo item.
    final key = '${op.uid}_${op.entityId}';
    await _storage.pendingOpsBox.put(key, op.toMap());
  }

  List<PendingOp> getPendingForUser(String uid) {
    final ops = <PendingOp>[];
    for (final value in _storage.pendingOpsBox.values) {
      if (value is Map) {
        final op = PendingOp.fromMap(value);
        if (op.uid == uid) ops.add(op);
      }
    }
    ops.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return ops;
  }

  Future<void> remove(String uid, String entityId) async {
    await _storage.pendingOpsBox.delete('${uid}_$entityId');
  }
}
