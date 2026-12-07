import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/features/overview/domain/entities/monthly_summary.dart';

/// Resumo mensal com total de dias treinados e contagem por ficha de treino.
class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({
    required this.summary,
    super.key,
  });

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      CupertinoIcons.calendar_today,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      '${summary.daysTrained}',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.daysTrained == 1
                          ? 'Dia treinado no mês'
                          : 'Dias treinados no mês',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      CupertinoIcons.flame_fill,
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      '${summary.totalWorkouts}',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.totalWorkouts == 1
                          ? 'Treino concluído'
                          : 'Treinos concluídos',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.lg),
        AppCard(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Treinos por ficha', style: AppTextStyles.headline),
              const SizedBox(height: AppSizes.md),
              if (summary.listCounts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
                  child: Text(
                    'Nenhum treino concluído neste mês.',
                    style: AppTextStyles.subheadline,
                  ),
                )
              else
                for (var i = 0; i < summary.listCounts.length; i++) ...[
                  _ListCountBar(
                    item: summary.listCounts[i],
                    maxCount: summary.listCounts.first.count,
                  ),
                  if (i < summary.listCounts.length - 1)
                    const SizedBox(height: AppSizes.md),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ListCountBar extends StatelessWidget {
  const _ListCountBar({
    required this.item,
    required this.maxCount,
  });

  final ListMonthlyCount item;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final accent = Color(item.colorValue);
    final ratio = maxCount > 0 ? item.count / maxCount : 0.0;
    final countLabel = item.count == 1 ? '1 vez' : '${item.count} vezes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: Text(
                item.listName,
                style: AppTextStyles.callout.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              countLabel,
              style: AppTextStyles.subheadline.copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.xs + 2),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusPill),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
      ],
    );
  }
}
