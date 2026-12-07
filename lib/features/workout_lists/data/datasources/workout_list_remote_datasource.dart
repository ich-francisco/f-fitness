import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:f_fitness/core/constants/firestore_paths.dart';
import 'package:f_fitness/features/workout_lists/data/models/workout_list_model.dart';

/// Acesso remoto às fichas de treino em `user/{uid}/workout_lists/{listId}`.
class WorkoutListRemoteDatasource {
  WorkoutListRemoteDatasource({required this.firestore});

  final FirebaseFirestore firestore;

  Stream<List<WorkoutListModel>> watchLists(String uid) {
    return firestore
        .collection(FirestorePaths.userWorkoutLists(uid))
        .orderBy('order')
        .snapshots()
        .map(
          (snap) => snap.docs.map(WorkoutListModel.fromFirestore).toList(),
        );
  }

  Future<WorkoutListModel?> getList(String uid, String listId) async {
    final doc = await firestore
        .doc(FirestorePaths.userWorkoutListDoc(uid, listId))
        .get();
    if (!doc.exists) return null;
    return WorkoutListModel.fromFirestore(doc);
  }

  Future<void> saveList(String uid, WorkoutListModel list) {
    return firestore
        .doc(FirestorePaths.userWorkoutListDoc(uid, list.id))
        .set(list.toFirestore());
  }

  Future<void> deleteList(String uid, String listId) {
    return firestore
        .doc(FirestorePaths.userWorkoutListDoc(uid, listId))
        .delete();
  }
}
