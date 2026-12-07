import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/cards/app_card.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';

enum WorkoutListTileAction { view, edit, delete }

/// Card de uma ficha na Tela 5 (Lista de Treino) com cor, resumo e ações.
class WorkoutListTile extends StatelessWidget {
  const WorkoutListTile({
    required this.list,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final WorkoutList list;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Future<void> _showActionsSheet(BuildContext context) async {
    final action = await AppDialogs.showActionSheet<WorkoutListTileAction>(
      context,
      title: list.name,
      actions: const [
        AppSheetAction(
          value: WorkoutListTileAction.view,
          label: 'Visualizar',
          icon: CupertinoIcons.eye,
        ),
        AppSheetAction(
          value: WorkoutListTileAction.edit,
          label: AppStrings.edit,
          icon: CupertinoIcons.pencil,
        ),
        AppSheetAction(
          value: WorkoutListTileAction.delete,
          label: AppStrings.delete,
          icon: CupertinoIcons.trash,
          isDestructive: true,
        ),
      ],
    );

    if (action == null) return;
    switch (action) {
      case WorkoutListTileAction.view:
        onTap();
      case WorkoutListTileAction.edit:
        onEdit();
      case WorkoutListTileAction.delete:
        onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(list.colorValue);
    final count = list.exercises.length;
    final countLabel = count == 1 ? '1 exercício' : '$count exercícios';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.lg,
        vertical: AppSizes.md + 2,
      ),
      child: Row(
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
                Text(
                  countLabel,
                  style: AppTextStyles.subheadline,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showActionsSheet(context),
            icon: const Icon(
              CupertinoIcons.ellipsis_circle,
              color: AppColors.primary,
              size: AppSizes.iconMd,
            ),
            tooltip: 'Opções da ficha',
          ),
        ],
      ),
    );
  }
}
