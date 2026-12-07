import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:f_fitness/features/workout_lists/data/models/workout_exercise_model.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';

class WorkoutListModel extends WorkoutList {
  const WorkoutListModel({
    required super.id,
    required super.name,
    required super.colorValue,
    required super.order,
    required super.exercises,
    required super.createdAt,
    required super.updatedAt,
  });

  factory WorkoutListModel.fromEntity(WorkoutList entity) {
    return WorkoutListModel(
      id: entity.id,
      name: entity.name,
      colorValue: entity.colorValue,
      order: entity.order,
      exercises: entity.exercises,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory WorkoutListModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return WorkoutListModel.fromMap({
      ...data,
      'id': doc.id,
    });
  }

  factory WorkoutListModel.fromMap(Map<dynamic, dynamic> map) {
    final rawExercises = map['exercises'] as List<dynamic>? ?? const [];
    final exercises = rawExercises
        .whereType<Map<dynamic, dynamic>>()
        .map(WorkoutExerciseModel.fromMap)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return WorkoutListModel(
      id: map['id'] as String? ?? '',
      name: (map['name'] as String?)?.trim() ?? '',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF2563EB,
      order: (map['order'] as num?)?.toInt() ?? 0,
      exercises: exercises,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'colorValue': colorValue,
      'order': order,
      'exercises': exercises
          .map((e) => WorkoutExerciseModel.fromEntity(e).toMap())
          .toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'order': order,
      'exercises': exercises
          .map((e) => WorkoutExerciseModel.fromEntity(e).toMap())
          .toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }
}
