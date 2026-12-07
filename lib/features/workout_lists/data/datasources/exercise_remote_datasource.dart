import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:f_fitness/core/constants/firestore_paths.dart';
import 'package:f_fitness/features/workout_lists/data/models/exercise_model.dart';

/// Lê o catálogo global da coleção `exercise` no Firestore.
class ExerciseRemoteDatasource {
  ExerciseRemoteDatasource({required this.firestore});

  final FirebaseFirestore firestore;

  Future<List<ExerciseModel>> fetchAll() async {
    final snapshot = await firestore
        .collection(FirestorePaths.exercises)
        .orderBy('name')
        .get();
    return snapshot.docs
        .map(ExerciseModel.fromFirestore)
        .where((e) => e.name.isNotEmpty)
        .toList();
  }
}
