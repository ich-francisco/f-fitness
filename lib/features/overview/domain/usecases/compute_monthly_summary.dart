import 'package:f_fitness/features/overview/domain/entities/monthly_summary.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

/// Calcula de forma pura o calendário e o resumo de treinos de um mês.
class ComputeMonthlySummary {
  const ComputeMonthlySummary();

  MonthlySummary call(
    List<WorkoutSession> sessions, {
    required int year,
    required int month,
  }) {
    final sessionsByDay = <int, List<WorkoutSession>>{};
    final countMap = <String, ListMonthlyCount>{};
    var totalWorkouts = 0;

    for (final session in sessions) {
      if (session.date.year != year || session.date.month != month) continue;

      totalWorkouts++;
      sessionsByDay.putIfAbsent(session.date.day, () => []).add(session);

      final existing = countMap[session.listId];
      if (existing == null) {
        countMap[session.listId] = ListMonthlyCount(
          listId: session.listId,
          listName: session.listName,
          colorValue: session.colorValue,
          count: 1,
        );
      } else {
        countMap[session.listId] = ListMonthlyCount(
          listId: existing.listId,
          listName: existing.listName,
          colorValue: existing.colorValue,
          count: existing.count + 1,
        );
      }
    }

    final listCounts = countMap.values.toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return MonthlySummary(
      year: year,
      month: month,
      daysTrained: sessionsByDay.length,
      totalWorkouts: totalWorkouts,
      sessionsByDay: sessionsByDay,
      listCounts: listCounts,
    );
  }
}
