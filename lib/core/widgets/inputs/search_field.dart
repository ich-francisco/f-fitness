import 'package:flutter/cupertino.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Campo de busca estilizado no padrão CupertinoSearchTextField.
class SearchField extends StatelessWidget {
  const SearchField({
    required this.placeholder,
    this.controller,
    this.onChanged,
    this.autofocus = false,
    super.key,
  });

  final String placeholder;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return CupertinoSearchTextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      placeholder: placeholder,
      backgroundColor: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.md,
      ),
      prefixIcon: const Icon(
        CupertinoIcons.search,
        color: AppColors.primary,
        size: AppSizes.iconSm,
      ),
      suffixIcon: const Icon(
        CupertinoIcons.clear_thick_circled,
        color: AppColors.primary,
        size: AppSizes.iconSm,
      ),
      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
      placeholderStyle: AppTextStyles.body.copyWith(color: AppColors.textMuted),
    );
  }
}
