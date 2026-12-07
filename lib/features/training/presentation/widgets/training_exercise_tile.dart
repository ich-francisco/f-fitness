import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/exercise_info_chips.dart';

/// Card de exercício durante o treino com opção de marcar como concluído.
class TrainingExerciseTile extends StatelessWidget {
  const TrainingExerciseTile({
    required this.exercise,
    required this.isCompleted,
    required this.accentColor,
    required this.onToggle,
    super.key,
  });

  final WorkoutExercise exercise;
  final bool isCompleted;
  final Color accentColor;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onToggle,
      accentColor: isCompleted ? accentColor : null,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.lg,
        vertical: AppSizes.md,
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isCompleted ? accentColor : AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: isCompleted ? accentColor : AppColors.border,
                width: 1.5,
              ),
            ),
            child: isCompleted
                ? const Icon(
                    CupertinoIcons.checkmark_alt,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTextStyles.headline.copyWith(
                    color: isCompleted
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                  ),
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
                Opacity(
                  opacity: isCompleted ? 0.55 : 1.0,
                  child: ExerciseInfoChips(
                    loadKg: exercise.loadKg,
                    sets: exercise.sets,
                    reps: exercise.reps,
                    accentColor: accentColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
