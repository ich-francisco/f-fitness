import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Seletor de cor para a ficha de treino (padrão iOS).
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    required this.selectedColorValue,
    required this.onSelect,
    super.key,
  });

  final int selectedColorValue;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSizes.xs, bottom: AppSizes.sm),
          child: Text(
            'Cor da ficha',
            style: AppTextStyles.subheadline.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Wrap(
          spacing: AppSizes.md,
          runSpacing: AppSizes.md,
          children: AppColors.workoutColors.map((color) {
            final value = color.toARGB32();
            final isSelected = value == selectedColorValue;
            return GestureDetector(
              onTap: () => onSelect(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: AppColors.textPrimary, width: 2.5)
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: isSelected
                    ? const Icon(
                        CupertinoIcons.checkmark_alt,
                        color: Colors.white,
                        size: 18,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
