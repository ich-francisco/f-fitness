import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/features/home/domain/entities/dashboard_stats.dart';
import 'package:f_fitness/features/home/domain/usecases/compute_dashboard_stats.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';

final computeDashboardStatsProvider = Provider<ComputeDashboardStats>(
  (_) => const ComputeDashboardStats(),
);

final dashboardStatsProvider = Provider<AsyncValue<DashboardStats>>((ref) {
  final sessionsAsync = ref.watch(sessionsProvider);
  final compute = ref.watch(computeDashboardStatsProvider);
  return sessionsAsync.whenData((sessions) => compute(sessions));
});
