import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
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

/// TELA 2 - CADASTRAR
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).signUpWithEmail(
          name: _nameController.text,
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
      showBackButton: true,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHeader(
              title: AppStrings.registerTitle,
              subtitle: AppStrings.registerSubtitle,
            ),
            const SizedBox(height: AppSizes.xl),
            AppTextField(
              label: AppStrings.fullNameLabel,
              hint: AppStrings.fullNameHint,
              controller: _nameController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              prefixIcon: CupertinoIcons.person,
              validator: Validators.fullName,
            ),
            const SizedBox(height: AppSizes.lg),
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
              autofillHints: const [AutofillHints.newPassword],
              validator: Validators.strongPassword,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSizes.xl),
            PrimaryButton(
              label: AppStrings.registerTitle,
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
              prefix: AppStrings.hasAccountPrefix,
              actionLabel: AppStrings.signInLink,
              onTap: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
