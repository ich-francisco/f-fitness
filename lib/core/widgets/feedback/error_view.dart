import 'package:flutter/cupertino.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';

/// Visualização padronizada de erro com botão para tentar novamente.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.exclamationmark_circle,
              size: 44,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              message,
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSizes.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: PrimaryButton(
                  label: AppStrings.retry,
                  onPressed: onRetry,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
