import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';

/// Seletor vertical de fichas de treino com expansão para visualizar os exercícios.
/// Ao tocar na ficha, o treino é iniciado.
class WorkoutListSelector extends StatefulWidget {
  const WorkoutListSelector({
    required this.lists,
    required this.onSelect,
    super.key,
  });

  final List<WorkoutList> lists;
  final ValueChanged<String> onSelect;

  @override
  State<WorkoutListSelector> createState() => _WorkoutListSelectorState();
}

class _WorkoutListSelectorState extends State<WorkoutListSelector> {
  final Set<String> _expandedIds = {};

  void _toggleExpand(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final list in widget.lists) ...[
          _SelectableWorkoutCard(
            list: list,
            isExpanded: _expandedIds.contains(list.id),
            onToggleExpand: () => _toggleExpand(list.id),
            onStart: () => widget.onSelect(list.id),
          ),
          const SizedBox(height: AppSizes.md),
        ],
      ],
    );
  }
}

class _SelectableWorkoutCard extends StatelessWidget {
  const _SelectableWorkoutCard({
    required this.list,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onStart,
  });

  final WorkoutList list;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final accent = Color(list.colorValue);
    final count = list.exercises.length;
    final countLabel = count == 1 ? '1 exercício' : '$count exercícios';

    return AppCard(
      onTap: onStart,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.lg,
        vertical: AppSizes.md + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 14,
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
                      list.name,
                      style: AppTextStyles.headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(countLabel, style: AppTextStyles.subheadline),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleExpand,
                icon: Icon(
                  isExpanded
                      ? CupertinoIcons.chevron_up
                      : CupertinoIcons.chevron_down,
                  color: AppColors.primary,
                  size: 20,
                ),
                tooltip: isExpanded ? 'Recolher exercícios' : 'Ver exercícios',
              ),
            ],
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: AppSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: AppSizes.md),
                  if (list.exercises.isEmpty)
                    Text(
                      'Nenhum exercício cadastrado.',
                      style: AppTextStyles.caption,
                    )
                  else
                    for (final ex in list.exercises) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.xs + 2),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            Expanded(
                              child: Text(
                                ex.name,
                                style: AppTextStyles.callout.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            Text(
                              ex.loadKg == 0
                                  ? '${ex.sets}x${ex.reps}'
                                  : '${ex.loadKg == ex.loadKg.truncateToDouble() ? ex.loadKg.toInt() : ex.loadKg.toStringAsFixed(1)} kg · ${ex.sets}x${ex.reps}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
