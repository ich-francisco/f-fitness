import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/utils/validators.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/inputs/app_text_field.dart';
import 'package:f_fitness/core/widgets/inputs/password_field.dart';
import 'package:f_fitness/core/widgets/layout/app_scaffold.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_controller.dart';
import 'package:f_fitness/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:f_fitness/features/auth/presentation/widgets/auth_header.dart';
import 'package:f_fitness/features/auth/presentation/widgets/social_auth_section.dart';

/// TELA 1 - LOGIN
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    ref.listen<AuthActionState>(authControllerProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        AppDialogs.showSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return AppScaffold(
      title: '',
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHeader(
              title: AppStrings.loginTitle,
              subtitle: AppStrings.loginSubtitle,
            ),
            const SizedBox(height: AppSizes.xl),
            AppTextField(
              label: AppStrings.emailLabel,
              hint: AppStrings.emailHint,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              prefixIcon: CupertinoIcons.mail,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSizes.lg),
            PasswordField(
              controller: _passwordController,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: Validators.password,
              onFieldSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: authState.isBusy
                    ? null
                    : () => context.pushNamed(RouteNames.forgotPassword),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: Text(
                  AppStrings.forgotPasswordLink,
                  style: AppTextStyles.callout.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            PrimaryButton(
              label: AppStrings.loginTitle,
              isLoading: authState.isLoading(AuthActionType.email),
              onPressed: authState.isBusy ? null : _submit,
            ),
            const SizedBox(height: AppSizes.xl),
            SocialAuthSection(
              isBusy: authState.isBusy,
              isGoogleLoading: authState.isLoading(AuthActionType.google),
              isAppleLoading: authState.isLoading(AuthActionType.apple),
              onGooglePressed: () =>
                  ref.read(authControllerProvider.notifier).signInWithGoogle(),
              onApplePressed: () =>
                  ref.read(authControllerProvider.notifier).signInWithApple(),
            ),
            const SizedBox(height: AppSizes.xl),
            AuthFooterLink(
              prefix: AppStrings.noAccountPrefix,
              actionLabel: AppStrings.createAccountLink,
              onTap: () => context.pushNamed(RouteNames.register),
            ),
          ],
        ),
      ),
    );
  }
}
