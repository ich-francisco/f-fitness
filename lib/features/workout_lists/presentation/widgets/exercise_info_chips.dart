import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Chips compactos exibindo carga, séries e repetições ("20 kg · 4x12").
class ExerciseInfoChips extends StatelessWidget {
  const ExerciseInfoChips({
    required this.loadKg,
    required this.sets,
    required this.reps,
    this.accentColor,
    super.key,
  });

  final double loadKg;
  final int sets;
  final int reps;
  final Color? accentColor;

  String get _loadFormatted {
    if (loadKg == 0) return 'Sem carga';
    final isWhole = loadKg == loadKg.truncateToDouble();
    final text = isWhole ? loadKg.toInt().toString() : loadKg.toStringAsFixed(1);
    return '$text kg';
  }

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.primary;

    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.xs,
      children: [
        _Chip(label: _loadFormatted, color: color),
        _Chip(label: '${sets}x$reps', color: color),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
