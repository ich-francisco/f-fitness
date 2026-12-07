import 'package:f_fitness/features/overview/domain/usecases/compute_monthly_summary.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compute = ComputeMonthlySummary();

  WorkoutSession makeSession({
    required String id,
    required DateTime date,
    required String listId,
    required String listName,
  }) {
    return WorkoutSession(
      id: id,
      listId: listId,
      listName: listName,
      colorValue: 0xFF2563EB,
      date: date,
      completedExerciseIds: const ['e1'],
      totalExercises: 1,
      completedAt: date,
    );
  }

  test('ComputeMonthlySummary agrupa dias e contagem por ficha no mês', () {
    final sessions = [
      makeSession(
        id: '1',
        date: DateTime(2026, 11, 2, 8),
        listId: 'a',
        listName: 'Treino A',
      ),
      makeSession(
        id: '2',
        date: DateTime(2026, 11, 2, 18),
        listId: 'b',
        listName: 'Treino B',
      ),
      makeSession(
        id: '3',
        date: DateTime(2026, 11, 5, 9),
        listId: 'a',
        listName: 'Treino A',
      ),
      makeSession(
        id: '4',
        date: DateTime(2026, 10, 29, 9),
        listId: 'a',
        listName: 'Treino A',
      ),
    ];

    final summary = compute(sessions, year: 2026, month: 11);

    expect(summary.daysTrained, 2); // dias 2 e 5
    expect(summary.totalWorkouts, 3);
    expect(summary.sessionsByDay[2]?.length, 2);
    expect(summary.listCounts.first.listId, 'a');
    expect(summary.listCounts.first.count, 2);
    expect(summary.listCounts.last.listId, 'b');
    expect(summary.listCounts.last.count, 1);
  });
}
