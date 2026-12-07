import 'package:equatable/equatable.dart';

/// Registro de um treino concluído (coleção `user/{uid}/sessions/{sessionId}`).
class WorkoutSession extends Equatable {
  const WorkoutSession({
    required this.id,
    required this.listId,
    required this.listName,
    required this.colorValue,
    required this.date,
    required this.completedExerciseIds,
    required this.totalExercises,
    required this.completedAt,
  });

  final String id;
  final String listId;
  final String listName;
  final int colorValue;
  final DateTime date;
  final List<String> completedExerciseIds;
  final int totalExercises;
  final DateTime completedAt;

  @override
  List<Object?> get props => [
        id,
        listId,
        listName,
        colorValue,
        date,
        completedExerciseIds,
        totalExercises,
        completedAt,
      ];
}
