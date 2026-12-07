import 'package:flutter/cupertino.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/utils/date_utils.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

/// Card exibindo o último treino concluído ou o estado vazio.
class LastWorkoutCard extends StatelessWidget {
  const LastWorkoutCard({
    required this.lastWorkout,
    this.onTap,
    super.key,
  });

  final WorkoutSession? lastWorkout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Último Treino', style: AppTextStyles.headline),
        const SizedBox(height: AppSizes.md),
        if (lastWorkout == null)
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg,
              vertical: AppSizes.xxl,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    CupertinoIcons.list_bullet_below_rectangle,
                    color: AppColors.textMuted,
                    size: 32,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    'Nenhum treino registrado',
                    style: AppTextStyles.subheadline,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          _LastWorkoutContent(session: lastWorkout!, onTap: onTap),
      ],
    );
  }
}

class _LastWorkoutContent extends StatelessWidget {
  const _LastWorkoutContent({required this.session, this.onTap});

  final WorkoutSession session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(session.colorValue);
    final completed = session.completedExerciseIds.length;
    final total = session.totalExercises;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 44,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(AppSizes.radiusPill),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.listName,
                  style: AppTextStyles.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${AppDateUtils.relativeDayLabel(session.date)} · $completed de $total exercícios',
                  style: AppTextStyles.subheadline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            CupertinoIcons.chevron_forward,
            color: AppColors.primary,
            size: 18,
          ),
        ],
      ),
    );
  }
}
