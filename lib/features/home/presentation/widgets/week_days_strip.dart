import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';

/// Faixa dos 7 dias da semana (Seg a Dom) marcando cada dia treinado com a cor da ficha.
class WeekDaysStrip extends StatelessWidget {
  const WeekDaysStrip({
    required this.weekDayColors,
    super.key,
  });

  final Map<int, int> weekDayColors;

  static const _labels = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final todayIndex = DateTime.now().weekday - DateTime.monday;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.lg,
      ),
      child: Row(
        children: List.generate(7, (index) {
          final colorValue = weekDayColors[index];
          final hasTrained = colorValue != null;
          final isToday = index == todayIndex;
          final dayColor = hasTrained ? Color(colorValue) : null;

          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: dayColor ?? Colors.transparent,
                    shape: BoxShape.circle,
                    border: hasTrained
                        ? null
                        : Border.all(
                            color: isToday
                                ? AppColors.primary.withValues(alpha: 0.45)
                                : AppColors.border,
                            width: isToday ? 1.5 : 1.0,
                          ),
                  ),
                  child: hasTrained
                      ? const Icon(
                          CupertinoIcons.checkmark_alt,
                          color: Colors.white,
                          size: 18,
                        )
                      : null,
                ),
                const SizedBox(height: AppSizes.xs + 2),
                Text(
                  _labels[index],
                  style: AppTextStyles.caption.copyWith(
                    color: isToday
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  ),
                  maxLines: 1,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
