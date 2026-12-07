import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/features/overview/domain/entities/monthly_summary.dart';
import 'package:f_fitness/features/overview/domain/usecases/compute_monthly_summary.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';

class SelectedMonthState {
  const SelectedMonthState({
    required this.year,
    required this.month,
    this.selectedDay,
  });

  final int year;
  final int month;
  final int? selectedDay;

  SelectedMonthState copyWith({
    int? year,
    int? month,
    int? selectedDay,
    bool clearSelectedDay = false,
  }) {
    return SelectedMonthState(
      year: year ?? this.year,
      month: month ?? this.month,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
    );
  }
}

class SelectedMonthNotifier extends Notifier<SelectedMonthState> {
  @override
  SelectedMonthState build() {
    final now = DateTime.now();
    return SelectedMonthState(year: now.year, month: now.month);
  }

  void previousMonth() {
    final prev = DateTime(state.year, state.month - 1, 1);
    state = SelectedMonthState(year: prev.year, month: prev.month);
  }

  void nextMonth() {
    final next = DateTime(state.year, state.month + 1, 1);
    state = SelectedMonthState(year: next.year, month: next.month);
  }

  void selectDay(int day) {
    if (state.selectedDay == day) {
      state = state.copyWith(clearSelectedDay: true);
    } else {
      state = state.copyWith(selectedDay: day);
    }
  }
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, SelectedMonthState>(
  SelectedMonthNotifier.new,
);

final computeMonthlySummaryProvider = Provider<ComputeMonthlySummary>(
  (_) => const ComputeMonthlySummary(),
);

final monthlySummaryProvider = Provider<AsyncValue<MonthlySummary>>((ref) {
  final sessionsAsync = ref.watch(sessionsProvider);
  final selected = ref.watch(selectedMonthProvider);
  final compute = ref.watch(computeMonthlySummaryProvider);

  return sessionsAsync.whenData(
    (sessions) => compute(
      sessions,
      year: selected.year,
      month: selected.month,
    ),
  );
});
