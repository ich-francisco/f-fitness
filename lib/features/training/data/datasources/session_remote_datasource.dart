import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:f_fitness/core/constants/firestore_paths.dart';
import 'package:f_fitness/features/training/data/models/workout_session_model.dart';

/// Acesso remoto às sessões concluídas em `user/{uid}/sessions/{sessionId}`.
class SessionRemoteDatasource {
  SessionRemoteDatasource({required this.firestore});

  final FirebaseFirestore firestore;

  Stream<List<WorkoutSessionModel>> watchSessions(String uid) {
    return firestore
        .collection(FirestorePaths.userSessions(uid))
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(WorkoutSessionModel.fromFirestore).toList(),
        );
  }

  Future<void> saveSession(String uid, WorkoutSessionModel session) {
    return firestore
        .doc(FirestorePaths.userSessionDoc(uid, session.id))
        .set(session.toFirestore());
  }
}
