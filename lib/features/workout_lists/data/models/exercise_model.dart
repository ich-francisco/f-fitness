import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';

/// Modelo do catálogo `exercise` (Firestore usa `muscle_group`).
class ExerciseModel extends Exercise {
  const ExerciseModel({
    required super.id,
    required super.name,
    required super.muscleGroup,
    required super.muscle,
  });

  factory ExerciseModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ExerciseModel(
      id: doc.id,
      name: (data['name'] as String?)?.trim() ?? '',
      muscleGroup: (data['muscle_group'] as String?)?.trim() ?? '',
      muscle: ((data['muscle'] ?? data['mucle']) as String?)?.trim() ?? '',
    );
  }

  factory ExerciseModel.fromMap(Map<dynamic, dynamic> map) {
    return ExerciseModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      muscleGroup: map['muscle_group'] as String? ?? '',
      muscle: map['muscle'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscle_group': muscleGroup,
      'muscle': muscle,
    };
  }
}
