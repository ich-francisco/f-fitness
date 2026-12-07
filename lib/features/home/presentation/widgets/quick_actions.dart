import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Botões de acesso rápido da Home (Treinar e Editar Fichas).
class QuickActions extends StatelessWidget {
  const QuickActions({
    required this.onTrainTap,
    required this.onEditListsTap,
    super.key,
  });

  final VoidCallback onTrainTap;
  final VoidCallback onEditListsTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ações Rápidas', style: AppTextStyles.headline),
        const SizedBox(height: AppSizes.md),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: CupertinoIcons.flame,
                label: 'Treinar',
                onTap: onTrainTap,
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: _QuickActionCard(
                icon: CupertinoIcons.doc_text,
                label: 'Editar Fichas',
                onTap: onEditListsTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.radiusLg);

    return Material(
      color: AppColors.primaryLight,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(height: AppSizes.sm),
              Text(
                label,
                style: AppTextStyles.callout.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
