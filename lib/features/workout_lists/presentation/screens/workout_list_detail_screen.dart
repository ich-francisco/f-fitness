import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:f_fitness/core/widgets/feedback/empty_state.dart';
import 'package:f_fitness/core/widgets/feedback/error_view.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/layout/app_scaffold.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/exercise_row.dart';

/// TELA 5.2 - VER LISTA DE TREINO
class WorkoutListDetailScreen extends ConsumerWidget {
  const WorkoutListDetailScreen({required this.listId, super.key});

  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(workoutListDetailProvider(listId));

    return detailAsync.when(
      loading: () => const AppScaffold(
        title: 'Ficha',
        showBackButton: true,
        hasBottomNav: true,
        scrollable: false,
        body: LoadingView(),
      ),
      error: (_, _) => AppScaffold(
        title: 'Ficha',
        showBackButton: true,
        hasBottomNav: true,
        scrollable: false,
        body: ErrorView(
          message: AppStrings.genericError,
          onRetry: () => ref.invalidate(workoutListDetailProvider(listId)),
        ),
      ),
      data: (list) {
        if (list == null) {
          return const AppScaffold(
            title: 'Ficha',
            showBackButton: true,
            hasBottomNav: true,
            scrollable: false,
            body: EmptyState(
              icon: CupertinoIcons.exclamationmark_circle,
              title: 'Ficha não encontrada',
              message: 'Esta ficha pode ter sido removida.',
            ),
          );
        }

        final accent = Color(list.colorValue);
        final count = list.exercises.length;
        final countLabel = count == 1 ? '1 exercício' : '$count exercícios';

        return AppScaffold(
          title: list.name,
          showBackButton: true,
          hasBottomNav: true,
          actions: [
            IconButton(
              onPressed: () => context.pushNamed(
                RouteNames.listEdit,
                pathParameters: {'id': list.id},
              ),
              icon: const Icon(
                CupertinoIcons.pencil,
                color: AppColors.primary,
              ),
              tooltip: AppStrings.edit,
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  border: Border.all(color: AppColors.separator, width: 0.8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusPill),
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(list.name, style: AppTextStyles.title),
                          const SizedBox(height: 2),
                          Text(countLabel, style: AppTextStyles.subheadline),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pushNamed(
                        RouteNames.listEdit,
                        pathParameters: {'id': list.id},
                      ),
                      child: Text(
                        AppStrings.edit,
                        style: AppTextStyles.callout.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.xl),
              const Text('Exercícios', style: AppTextStyles.headline),
              const SizedBox(height: AppSizes.md),
              if (list.exercises.isEmpty)
                const EmptyState(
                  icon: CupertinoIcons.list_bullet,
                  title: 'Sem exercícios',
                  message: 'Edite esta ficha para adicionar exercícios.',
                )
              else
                for (final exercise in list.exercises) ...[
                  ExerciseRow(
                    exercise: exercise,
                    accentColor: accent,
                  ),
                  const SizedBox(height: AppSizes.md),
                ],
              const SizedBox(height: AppSizes.sm),
              PrimaryButton(
                label: 'Treinar esta ficha',
                icon: CupertinoIcons.flame_fill,
                onPressed: () => context.goNamed(
                  RouteNames.train,
                  queryParameters: {'listId': list.id},
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
