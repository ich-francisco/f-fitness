import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/buttons/secondary_button.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/feedback/empty_state.dart';
import 'package:f_fitness/core/widgets/feedback/error_view.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/layout/responsive_padding.dart';
import 'package:f_fitness/features/training/presentation/providers/training_controller.dart';
import 'package:f_fitness/features/training/presentation/widgets/finish_workout_button.dart';
import 'package:f_fitness/features/training/presentation/widgets/training_exercise_tile.dart';
import 'package:f_fitness/features/training/presentation/widgets/training_progress_header.dart';
import 'package:f_fitness/features/training/presentation/widgets/workout_list_selector.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';

/// TELA 6 - TREINAR
class TrainingScreen extends ConsumerStatefulWidget {
  const TrainingScreen({this.initialListId, super.key});

  final String? initialListId;

  @override
  ConsumerState<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends ConsumerState<TrainingScreen> {
  String? _lastAppliedInitialId;

  @override
  void initState() {
    super.initState();
    _applyInitialListIfNeeded();
  }

  @override
  void didUpdateWidget(covariant TrainingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialListId != widget.initialListId) {
      _applyInitialListIfNeeded();
    }
  }

  void _applyInitialListIfNeeded() {
    final id = widget.initialListId;
    if (id != null && id.isNotEmpty && id != _lastAppliedInitialId) {
      _lastAppliedInitialId = id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(trainingControllerProvider.notifier).selectList(id);
        }
      });
    }
  }

  Future<void> _cancelWorkout() async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Cancelar treino',
      message:
          'Deseja cancelar o treino atual? O progresso marcado será perdido.',
      confirmLabel: 'Cancelar treino',
      cancelLabel: 'Continuar',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(trainingControllerProvider.notifier).cancelWorkout();
  }

  Future<void> _finishWorkout(WorkoutList selectedList) async {
    final trainingState = ref.read(trainingControllerProvider);
    final completedCount = selectedList.exercises
        .where((e) => trainingState.completedExerciseIds.contains(e.id))
        .length;
    final totalCount = selectedList.exercises.length;

    if (completedCount < totalCount) {
      final remaining = totalCount - completedCount;
      final confirmed = await AppDialogs.confirm(
        context,
        title: 'Concluir treino?',
        message: remaining == 1
            ? 'Ainda falta 1 exercício não marcado. Deseja concluir a lista mesmo assim?'
            : 'Ainda faltam $remaining exercícios não marcados. Deseja concluir a lista mesmo assim?',
        confirmLabel: AppStrings.finishWorkout,
      );
      if (!confirmed || !mounted) return;
    }

    final ok = await ref
        .read(trainingControllerProvider.notifier)
        .finishWorkout(selectedList);

    if (!mounted) return;
    if (ok) {
      AppDialogs.showSnackBar(
        context,
        'Treino "${selectedList.name}" concluído!',
      );
      context.goNamed(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final listsAsync = ref.watch(workoutListsProvider);
    final trainingState = ref.watch(trainingControllerProvider);

    ref.listen<TrainingState>(trainingControllerProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        AppDialogs.showSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.trainingTitle),
      ),
      body: SafeArea(
        bottom: false,
        child: listsAsync.when(
          loading: () => const LoadingView(),
          error: (_, _) => ErrorView(
            message: AppStrings.genericError,
            onRetry: () => ref.invalidate(workoutListsProvider),
          ),
          data: (lists) {
            if (lists.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(
                  bottom: AppSizes.navBarBottomClearance,
                ),
                child: EmptyState(
                  icon: CupertinoIcons.flame,
                  title: 'Nenhuma ficha disponível',
                  message:
                      'Crie sua primeira ficha de treino para começar a treinar.',
                  actionLabel: AppStrings.createListButton,
                  onAction: () => context.pushNamed(RouteNames.listNew),
                ),
              );
            }

            WorkoutList? selectedList;
            if (trainingState.selectedListId != null) {
              for (final list in lists) {
                if (list.id == trainingState.selectedListId) {
                  selectedList = list;
                  break;
                }
              }
            }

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
                  child: selectedList == null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Escolha sua ficha',
                              style: AppTextStyles.headline,
                            ),
                            const SizedBox(height: AppSizes.xs),
                            const Text(
                              'Toque em uma ficha para iniciar ou expanda para ver os exercícios.',
                              style: AppTextStyles.subheadline,
                            ),
                            const SizedBox(height: AppSizes.lg),
                            WorkoutListSelector(
                              lists: lists,
                              onSelect: (id) => ref
                                  .read(trainingControllerProvider.notifier)
                                  .selectList(id),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TrainingProgressHeader(
                              listName: selectedList.name,
                              completedCount: selectedList.exercises
                                  .where(
                                    (e) => trainingState.completedExerciseIds
                                        .contains(e.id),
                                  )
                                  .length,
                              totalCount: selectedList.exercises.length,
                              accentColor: Color(selectedList.colorValue),
                            ),
                            const SizedBox(height: AppSizes.lg),
                            for (final exercise in selectedList.exercises) ...[
                              TrainingExerciseTile(
                                exercise: exercise,
                                isCompleted: trainingState.completedExerciseIds
                                    .contains(exercise.id),
                                accentColor: Color(selectedList.colorValue),
                                onToggle: () => ref
                                    .read(trainingControllerProvider.notifier)
                                    .toggleExercise(exercise.id),
                              ),
                              const SizedBox(height: AppSizes.md),
                            ],
                            const SizedBox(height: AppSizes.sm),
                            FinishWorkoutButton(
                              isLoading: trainingState.isSubmitting,
                              accentColor: Color(selectedList.colorValue),
                              onPressed: () => _finishWorkout(selectedList!),
                            ),
                            const SizedBox(height: AppSizes.md),
                            SecondaryButton(
                              label: 'Cancelar treino',
                              foregroundColor: AppColors.error,
                              onPressed: trainingState.isSubmitting
                                  ? null
                                  : _cancelWorkout,
                            ),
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
