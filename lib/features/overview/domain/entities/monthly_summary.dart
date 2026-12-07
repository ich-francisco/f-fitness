import 'package:equatable/equatable.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

class ListMonthlyCount extends Equatable {
  const ListMonthlyCount({
    required this.listId,
    required this.listName,
    required this.colorValue,
    required this.count,
  });

  final String listId;
  final String listName;
  final int colorValue;
  final int count;

  @override
  List<Object?> get props => [listId, listName, colorValue, count];
}

/// Resumo mensal exibido na Tela 7 (Overview).
class MonthlySummary extends Equatable {
  const MonthlySummary({
    required this.year,
    required this.month,
    required this.daysTrained,
    required this.totalWorkouts,
    required this.sessionsByDay,
    required this.listCounts,
  });

  final int year;
  final int month;
  final int daysTrained;
  final int totalWorkouts;
  final Map<int, List<WorkoutSession>> sessionsByDay;
  final List<ListMonthlyCount> listCounts;

  @override
  List<Object?> get props => [
        year,
        month,
        daysTrained,
        totalWorkouts,
        sessionsByDay,
        listCounts,
      ];
}
