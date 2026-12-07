import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/buttons/social_sign_in_button.dart';

/// Divisor "ou" seguido dos botões de login/cadastro com Google e Apple.
class SocialAuthSection extends StatelessWidget {
  const SocialAuthSection({
    required this.onGooglePressed,
    required this.onApplePressed,
    this.isGoogleLoading = false,
    this.isAppleLoading = false,
    this.isBusy = false,
    super.key,
  });

  final VoidCallback onGooglePressed;
  final VoidCallback onApplePressed;
  final bool isGoogleLoading;
  final bool isAppleLoading;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.separator)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Text(
                AppStrings.orDivider,
                style: AppTextStyles.subheadline,
              ),
            ),
            const Expanded(child: Divider(color: AppColors.separator)),
          ],
        ),
        const SizedBox(height: AppSizes.lg),
        SocialSignInButton(
          provider: SocialProviderType.google,
          label: AppStrings.continueWithGoogle,
          isLoading: isGoogleLoading,
          onPressed: isBusy ? null : onGooglePressed,
        ),
        const SizedBox(height: AppSizes.md),
        SocialSignInButton(
          provider: SocialProviderType.apple,
          label: AppStrings.continueWithApple,
          isLoading: isAppleLoading,
          onPressed: isBusy ? null : onApplePressed,
        ),
      ],
    );
  }
}
