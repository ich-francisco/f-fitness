import 'package:f_fitness/core/utils/date_utils.dart';
import 'package:f_fitness/features/home/domain/entities/dashboard_stats.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

/// Calcula de forma pura as métricas do dashboard da Home a partir das sessões.
class ComputeDashboardStats {
  const ComputeDashboardStats();

  DashboardStats call(List<WorkoutSession> sessions, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = AppDateUtils.dateOnly(reference);

    if (sessions.isEmpty) {
      return const DashboardStats(
        daysTrained: 0,
        streak: 0,
        workoutsThisWeek: 0,
        weekDayColors: {},
      );
    }

    // Ordena da mais recente para a mais antiga.
    final sorted = List<WorkoutSession>.from(sessions)
      ..sort((a, b) => b.date.compareTo(a.date));

    // Dias distintos treinados em todo o histórico.
    final distinctDays = <DateTime>{
      for (final s in sorted) AppDateUtils.dateOnly(s.date),
    };

    // Sequência de dias consecutivos até hoje (ou até ontem se ainda não treinou hoje).
    var streak = 0;
    var cursor = distinctDays.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (distinctDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Semana atual (segunda a domingo).
    final weekStart = AppDateUtils.startOfWeek(today);
    final weekEnd = weekStart.add(const Duration(days: 7));
    var workoutsThisWeek = 0;
    final weekDayColors = <int, int>{};

    for (final s in sorted) {
      final day = AppDateUtils.dateOnly(s.date);
      if (!day.isBefore(weekStart) && day.isBefore(weekEnd)) {
        workoutsThisWeek++;
        final weekdayIndex = day.weekday - DateTime.monday; // 0..6
        // Como está ordenado da mais recente para a mais antiga, mantém o último treino do dia.
        weekDayColors.putIfAbsent(weekdayIndex, () => s.colorValue);
      }
    }

    return DashboardStats(
      daysTrained: distinctDays.length,
      streak: streak,
      workoutsThisWeek: workoutsThisWeek,
      weekDayColors: weekDayColors,
      lastWorkout: sorted.first,
    );
  }
}
