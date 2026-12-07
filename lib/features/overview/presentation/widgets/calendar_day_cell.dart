import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

/// Célula de um dia no calendário mensal, marcada com a cor do treino executado.
class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    required this.day,
    required this.sessions,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final int day;
  final List<WorkoutSession> sessions;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasSessions = sessions.isNotEmpty;
    final primaryColor =
        hasSessions ? Color(sessions.first.colorValue) : null;

    return InkWell(
      onTap: hasSessions ? onTap : null,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primaryColor ?? Colors.transparent,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: AppColors.textPrimary, width: 2)
                  : (isToday && !hasSessions
                      ? Border.all(color: AppColors.primary, width: 1.5)
                      : null),
            ),
            child: Text(
              '$day',
              style: AppTextStyles.callout.copyWith(
                fontSize: 14,
                fontWeight:
                    hasSessions || isToday ? FontWeight.w700 : FontWeight.w500,
                color: hasSessions
                    ? Colors.white
                    : (isToday ? AppColors.primary : AppColors.textPrimary),
              ),
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 6,
            child: sessions.length > 1
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final s in sessions.take(3)) ...[
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: Color(s.colorValue),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
