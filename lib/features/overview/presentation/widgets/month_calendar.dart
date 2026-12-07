import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/utils/date_utils.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/features/overview/presentation/widgets/calendar_day_cell.dart';
import 'package:f_fitness/features/training/domain/entities/workout_session.dart';

/// Calendário mensal próprio (sem dependência externa) marcando os dias com a cor do treino.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    required this.year,
    required this.month,
    required this.sessionsByDay,
    required this.selectedDay,
    required this.onSelectDay,
    super.key,
  });

  final int year;
  final int month;
  final Map<int, List<WorkoutSession>> sessionsByDay;
  final int? selectedDay;
  final ValueChanged<int> onSelectDay;

  static const _weekHeaders = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth = now.year == year && now.month == month;
    final firstWeekday = DateTime(year, month, 1).weekday; // 1=Seg..7=Dom
    final leadingEmpty = firstWeekday - DateTime.monday;
    final totalDays = AppDateUtils.daysInMonth(year, month);
    final totalCells = leadingEmpty + totalDays;
    final rows = (totalCells / 7).ceil();

    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        children: [
          Row(
            children: _weekHeaders
                .map(
                  (label) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.sm),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          for (var r = 0; r < rows; r++)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.xs),
              child: Row(
                children: List.generate(7, (c) {
                  final cellIndex = r * 7 + c;
                  final day = cellIndex - leadingEmpty + 1;
                  if (day < 1 || day > totalDays) {
                    return const Expanded(child: SizedBox(height: 44));
                  }

                  return Expanded(
                    child: SizedBox(
                      height: 44,
                      child: CalendarDayCell(
                        day: day,
                        sessions: sessionsByDay[day] ?? const [],
                        isToday: isCurrentMonth && now.day == day,
                        isSelected: selectedDay == day,
                        onTap: () => onSelectDay(day),
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
