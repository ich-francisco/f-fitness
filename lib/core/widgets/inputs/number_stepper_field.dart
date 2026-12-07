import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Controle numérico (+/-) com digitação manual e indicação visual de erro.
class NumberStepperField extends StatelessWidget {
  const NumberStepperField({
    required this.label,
    required this.controller,
    required this.onDecrement,
    required this.onIncrement,
    required this.onChanged,
    this.unitSuffix,
    this.allowDecimal = false,
    this.errorText,
    this.canDecrement = true,
    this.canIncrement = true,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final ValueChanged<String> onChanged;
  final String? unitSuffix;
  final bool allowDecimal;
  final String? errorText;
  final bool canDecrement;
  final bool canIncrement;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final borderColor = hasError ? AppColors.error : AppColors.separator;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(
              color: borderColor,
              width: hasError ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.callout.copyWith(
                    color: hasError ? AppColors.error : AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _StepButton(
                icon: CupertinoIcons.minus,
                enabled: canDecrement,
                onTap: onDecrement,
              ),
              SizedBox(
                width: 84,
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: allowDecimal,
                  ),
                  style: AppTextStyles.headline.copyWith(
                    color: hasError ? AppColors.error : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    suffixText: unitSuffix,
                    suffixStyle: AppTextStyles.caption.copyWith(
                      color: hasError
                          ? AppColors.error
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              _StepButton(
                icon: CupertinoIcons.plus,
                enabled: canIncrement,
                onTap: onIncrement,
              ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: AppSizes.sm, top: 4),
            child: Text(
              errorText!,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.primaryLight : AppColors.background,
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: AppSizes.iconSm,
            color: enabled
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
