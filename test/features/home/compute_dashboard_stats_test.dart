import 'package:f_fitness/features/home/domain/usecases/compute_dashboard_stats.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compute = ComputeDashboardStats();

  WorkoutSession makeSession({
    required String id,
    required DateTime date,
    String listId = 'l1',
    String listName = 'Treino A',
    int colorValue = 0xFF2563EB,
  }) {
    return WorkoutSession(
      id: id,
      listId: listId,
      listName: listName,
      colorValue: colorValue,
      date: date,
      completedExerciseIds: const ['e1'],
      totalExercises: 1,
      completedAt: date,
    );
  }

  test('ComputeDashboardStats calcula dias treinados, sequência e semana', () {
    // Quarta-feira, 18/11/2026
    final now = DateTime(2026, 11, 18, 14);
    final sessions = [
      makeSession(id: '1', date: DateTime(2026, 11, 16, 8), colorValue: 0xFF2563EB), // seg
      makeSession(id: '2', date: DateTime(2026, 11, 17, 9), colorValue: 0xFF34C759), // ter
      makeSession(id: '3', date: DateTime(2026, 11, 10, 18)), // semana passada
    ];

    final stats = compute(sessions, now: now);

    // Hoje (qua) ainda não treinou, mas treinou ontem (ter) e anteontem (seg) -> sequência 2.
    expect(stats.daysTrained, 3);
    expect(stats.streak, 2);
    expect(stats.workoutsThisWeek, 2);
    expect(stats.weekDayColors[0], 0xFF2563EB);
    expect(stats.weekDayColors[1], 0xFF34C759);
    expect(stats.lastWorkout?.id, '2');
  });
}
