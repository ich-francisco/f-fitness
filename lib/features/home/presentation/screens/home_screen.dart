import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/widgets/feedback/error_view.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/layout/responsive_padding.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/home/presentation/providers/dashboard_provider.dart';
import 'package:f_fitness/features/home/presentation/widgets/greeting_header.dart';
import 'package:f_fitness/features/home/presentation/widgets/last_workout_card.dart';
import 'package:f_fitness/features/home/presentation/widgets/quick_actions.dart';
import 'package:f_fitness/features/home/presentation/widgets/stats_row.dart';
import 'package:f_fitness/features/home/presentation/widgets/week_days_strip.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';

/// TELA 4 - HOME
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: statsAsync.when(
          loading: () => const LoadingView(),
          error: (_, _) => ErrorView(
            message: AppStrings.genericError,
            onRetry: () => ref.invalidate(sessionsProvider),
          ),
          data: (stats) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.lg,
              AppSizes.xxl,
              AppSizes.lg,
              AppSizes.navBarBottomClearance,
            ),
            children: [
              ResponsivePadding(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GreetingHeader(fullName: user?.name ?? 'Aluno'),
                    const SizedBox(height: AppSizes.xl),
                    StatsRow(
                      daysTrained: stats.daysTrained,
                      streak: stats.streak,
                      workoutsThisWeek: stats.workoutsThisWeek,
                    ),
                    const SizedBox(height: AppSizes.lg),
                    WeekDaysStrip(weekDayColors: stats.weekDayColors),
                    const SizedBox(height: AppSizes.xl),
                    QuickActions(
                      onTrainTap: () => context.goNamed(RouteNames.train),
                      onEditListsTap: () => context.goNamed(RouteNames.lists),
                    ),
                    const SizedBox(height: AppSizes.xl),
                    LastWorkoutCard(
                      lastWorkout: stats.lastWorkout,
                      onTap: stats.lastWorkout == null
                          ? null
                          : () => context.goNamed(RouteNames.overview),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
