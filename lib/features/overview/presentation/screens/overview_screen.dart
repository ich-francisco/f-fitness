import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/core/widgets/feedback/error_view.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/layout/responsive_padding.dart';
import 'package:f_fitness/features/overview/presentation/providers/overview_provider.dart';
import 'package:f_fitness/features/overview/presentation/widgets/month_calendar.dart';
import 'package:f_fitness/features/overview/presentation/widgets/month_selector.dart';
import 'package:f_fitness/features/overview/presentation/widgets/monthly_summary_card.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';
import 'package:f_fitness/features/training/presentation/providers/sessions_provider.dart';

/// TELA 7 - OVERVIEW
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedMonthProvider);
    final summaryAsync = ref.watch(monthlySummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.overviewTitle),
      ),
      body: SafeArea(
        bottom: false,
        child: summaryAsync.when(
          loading: () => const LoadingView(),
          error: (_, _) => ErrorView(
            message: AppStrings.genericError,
            onRetry: () => ref.invalidate(sessionsProvider),
          ),
          data: (summary) {
            final selectedSessions = selected.selectedDay != null
                ? (summary.sessionsByDay[selected.selectedDay!] ??
                    const <WorkoutSession>[])
                : const <WorkoutSession>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.lg,
                AppSizes.md,
                AppSizes.lg,
                AppSizes.navBarBottomClearance,
              ),
              children: [
                ResponsivePadding(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MonthSelector(
                        year: selected.year,
                        month: selected.month,
                        onPrevious: () => ref
                            .read(selectedMonthProvider.notifier)
                            .previousMonth(),
                        onNext: () => ref
                            .read(selectedMonthProvider.notifier)
                            .nextMonth(),
                      ),
                      const SizedBox(height: AppSizes.md),
                      MonthCalendar(
                        year: selected.year,
                        month: selected.month,
                        sessionsByDay: summary.sessionsByDay,
                        selectedDay: selected.selectedDay,
                        onSelectDay: (day) => ref
                            .read(selectedMonthProvider.notifier)
                            .selectDay(day),
                      ),
                      if (selectedSessions.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.md),
                        AppCard(
                          padding: const EdgeInsets.all(AppSizes.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dia ${selected.selectedDay}/${selected.month.toString().padLeft(2, '0')}',
                                style: AppTextStyles.headline,
                              ),
                              const SizedBox(height: AppSizes.sm),
                              for (final s in selectedSessions) ...[
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSizes.xs,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Color(s.colorValue),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: AppSizes.sm),
                                      Expanded(
                                        child: Text(
                                          s.listName,
                                          style: AppTextStyles.callout.copyWith(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${s.completedExerciseIds.length}/${s.totalExercises} ex.',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSizes.lg),
                      MonthlySummaryCard(summary: summary),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
