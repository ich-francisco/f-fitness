import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/feedback/empty_state.dart';
import 'package:f_fitness/core/widgets/feedback/error_view.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/inputs/search_field.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/exercise.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/exercise_search_provider.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';

/// Bottom sheet para pesquisar um exercício no catálogo pelo nome ou grupo muscular.
class ExerciseSearchSheet extends ConsumerStatefulWidget {
  const ExerciseSearchSheet({super.key});

  static Future<Exercise?> show(BuildContext context) {
    return showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      builder: (_) => const ExerciseSearchSheet(),
    );
  }

  @override
  ConsumerState<ExerciseSearchSheet> createState() =>
      _ExerciseSearchSheetState();
}

class _ExerciseSearchSheetState extends ConsumerState<ExerciseSearchSheet> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(exerciseSearchFilterProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredAsync = ref.watch(filteredExercisesProvider);
    final groups = ref.watch(muscleGroupsProvider);
    final selectedGroup = ref.watch(exerciseSearchFilterProvider).muscleGroup;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: AppSizes.md),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSizes.radiusPill),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.lg,
                AppSizes.lg,
                AppSizes.lg,
                AppSizes.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Adicionar exercício', style: AppTextStyles.title),
                  const SizedBox(height: AppSizes.md),
                  SearchField(
                    controller: _searchController,
                    placeholder: 'Buscar exercício (ex.: Supino, Elevação...)',
                    onChanged: (value) => ref
                        .read(exerciseSearchFilterProvider.notifier)
                        .setQuery(value),
                  ),
                ],
              ),
            ),
            if (groups.isNotEmpty)
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                  itemCount: groups.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSizes.sm),
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final label = isAll ? 'Todos' : groups[index - 1];
                    final isSelected = isAll
                        ? selectedGroup == null
                        : selectedGroup == label;

                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (_) => ref
                          .read(exerciseSearchFilterProvider.notifier)
                          .setMuscleGroup(isAll ? null : label),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      showCheckmark: false,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.separator,
                      ),
                      labelStyle: AppTextStyles.caption.copyWith(
                        color: isSelected
                            ? AppColors.textOnPrimary
                            : AppColors.textBody,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: AppSizes.sm),
            Expanded(
              child: filteredAsync.when(
                loading: () => const LoadingView(
                  message: 'Carregando exercícios...',
                ),
                error: (err, _) => ErrorView(
                  message: err.toString().replaceFirst('Exception: ', ''),
                  onRetry: () => ref.invalidate(exerciseCatalogProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return const EmptyState(
                      icon: CupertinoIcons.search,
                      title: 'Nenhum exercício encontrado',
                      message: 'Tente buscar por outro nome ou grupo muscular.',
                    );
                  }
                  return ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.lg,
                      AppSizes.sm,
                      AppSizes.lg,
                      AppSizes.xl,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
                    itemBuilder: (context, index) {
                      final exercise = items[index];
                      return Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                            side: const BorderSide(
                              color: AppColors.separator,
                              width: 0.7,
                            ),
                          ),
                          title: Text(
                            exercise.name,
                            style: AppTextStyles.headline,
                          ),
                          subtitle: Text(
                            exercise.muscle.isNotEmpty
                                ? '${exercise.muscleGroup} · ${exercise.muscle}'
                                : exercise.muscleGroup,
                            style: AppTextStyles.caption,
                          ),
                          trailing: const Icon(
                            CupertinoIcons.plus_circle_fill,
                            color: AppColors.primary,
                          ),
                          onTap: () => Navigator.of(context).pop(exercise),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
