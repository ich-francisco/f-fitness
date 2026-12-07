import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/exercise_info_chips.dart';

/// Linha de exercício dentro do formulário (5.1) ou detalhe da ficha (5.2).
class ExerciseRow extends StatelessWidget {
  const ExerciseRow({
    required this.exercise,
    this.accentColor,
    this.onEdit,
    this.onRemove,
    this.dragIndex,
    super.key,
  });

  final WorkoutExercise exercise;
  final Color? accentColor;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.lg,
        vertical: AppSizes.md,
      ),
      onTap: onEdit,
      child: Row(
        children: [
          if (dragIndex != null) ...[
            ReorderableDragStartListener(
              index: dragIndex!,
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.xs,
                  vertical: AppSizes.sm,
                ),
                child: Icon(
                  CupertinoIcons.bars,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTextStyles.headline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (exercise.muscleGroup.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    exercise.muscle.isNotEmpty
                        ? '${exercise.muscleGroup} · ${exercise.muscle}'
                        : exercise.muscleGroup,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppSizes.sm),
                ExerciseInfoChips(
                  loadKg: exercise.loadKg,
                  sets: exercise.sets,
                  reps: exercise.reps,
                  accentColor: accentColor,
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(
                CupertinoIcons.pencil,
                color: AppColors.primary,
                size: AppSizes.iconMd,
              ),
              tooltip: 'Editar carga e séries',
            ),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                CupertinoIcons.trash,
                color: AppColors.error,
                size: AppSizes.iconMd,
              ),
              tooltip: 'Remover exercício',
            ),
        ],
      ),
    );
  }
}
