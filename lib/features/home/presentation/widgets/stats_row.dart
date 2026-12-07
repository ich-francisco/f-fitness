import 'package:flutter/cupertino.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';

/// Linha com os 3 cards de métricas da Home (Dias Treinados, Sequência, Esta Semana).
class StatsRow extends StatelessWidget {
  const StatsRow({
    required this.daysTrained,
    required this.streak,
    required this.workoutsThisWeek,
    super.key,
  });

  final int daysTrained;
  final int streak;
  final int workoutsThisWeek;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 300;
        final cards = [
          _DashboardStatTile(
            icon: CupertinoIcons.calendar,
            value: '$daysTrained',
            label: 'Dias Treinados',
            accentColor: AppColors.primary,
          ),
          _DashboardStatTile(
            icon: CupertinoIcons.flame_fill,
            value: '$streak',
            label: 'Sequência',
            accentColor: AppColors.warning,
          ),
          _DashboardStatTile(
            icon: CupertinoIcons.chart_bar_fill,
            value: '$workoutsThisWeek',
            label: 'Esta Semana',
            accentColor: AppColors.success,
          ),
        ];

        if (isNarrow) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                cards[i],
                if (i < cards.length - 1) const SizedBox(height: AppSizes.sm),
              ],
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: AppSizes.md),
            Expanded(child: cards[1]),
            const SizedBox(width: AppSizes.md),
            Expanded(child: cards[2]),
          ],
        );
      },
    );
  }
}

class _DashboardStatTile extends StatelessWidget {
  const _DashboardStatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.accentColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accentColor, size: 22),
          const SizedBox(height: AppSizes.sm),
          Text(
            value,
            style: AppTextStyles.title.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
