import 'package:equatable/equatable.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

/// Dados agregados exibidos no dashboard da Home (Tela 4).
class DashboardStats extends Equatable {
  const DashboardStats({
    required this.daysTrained,
    required this.streak,
    required this.workoutsThisWeek,
    required this.weekDayColors,
    this.lastWorkout,
  });

  final int daysTrained;
  final int streak;
  final int workoutsThisWeek;

  /// Mapa de índice do dia da semana (0 = Seg .. 6 = Dom) para a cor do treino
  /// executado naquele dia (quando houve treino).
  final Map<int, int> weekDayColors;
  final WorkoutSession? lastWorkout;

  @override
  List<Object?> get props => [
        daysTrained,
        streak,
        workoutsThisWeek,
        weekDayColors,
        lastWorkout,
      ];
}
