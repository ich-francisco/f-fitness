import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

class WorkoutSessionModel extends WorkoutSession {
  const WorkoutSessionModel({
    required super.id,
    required super.listId,
    required super.listName,
    required super.colorValue,
    required super.date,
    required super.completedExerciseIds,
    required super.totalExercises,
    required super.completedAt,
  });

  factory WorkoutSessionModel.fromEntity(WorkoutSession entity) {
    return WorkoutSessionModel(
      id: entity.id,
      listId: entity.listId,
      listName: entity.listName,
      colorValue: entity.colorValue,
      date: entity.date,
      completedExerciseIds: entity.completedExerciseIds,
      totalExercises: entity.totalExercises,
      completedAt: entity.completedAt,
    );
  }

  factory WorkoutSessionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final completedRaw = data['completedExerciseIds'] as List<dynamic>? ?? const [];

    return WorkoutSessionModel(
      id: doc.id,
      listId: data['listId'] as String? ?? '',
      listName: data['listName'] as String? ?? 'Treino',
      colorValue: (data['colorValue'] as num?)?.toInt() ?? 0xFF2563EB,
      date: _parseDate(data['date']),
      completedExerciseIds: completedRaw.whereType<String>().toList(),
      totalExercises: (data['totalExercises'] as num?)?.toInt() ?? 0,
      completedAt: _parseDate(data['completedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'listId': listId,
      'listName': listName,
      'colorValue': colorValue,
      'date': Timestamp.fromDate(date),
      'completedExerciseIds': completedExerciseIds,
      'totalExercises': totalExercises,
      'completedAt': Timestamp.fromDate(completedAt),
    };
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }
}
