import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/utils/validators.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/inputs/password_field.dart';
import 'package:f_fitness/core/widgets/layout/app_scaffold.dart';
import 'package:f_fitness/features/profile/presentation/providers/profile_controller.dart';

/// Tela para alterar a senha (disponível para contas com e-mail e senha).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final ok = await ref
        .read(profileControllerProvider.notifier)
        .changePassword(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
        );
    if (!mounted) return;
    if (ok) {
      AppDialogs.showSnackBar(context, 'Senha alterada com sucesso!');
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);

    ref.listen<ProfileActionState>(profileControllerProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        AppDialogs.showSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return AppScaffold(
      title: 'Alterar senha',
      showBackButton: true,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PasswordField(
              label: 'Senha atual',
              controller: _currentController,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            const SizedBox(height: AppSizes.lg),
            PasswordField(
              label: 'Nova senha',
              controller: _newController,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final base = Validators.strongPassword(value);
                if (base != null) return base;
                if (value == _currentController.text) {
                  return 'A nova senha deve ser diferente da senha atual';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSizes.lg),
            PasswordField(
              label: 'Confirmar nova senha',
              controller: _confirmController,
              textInputAction: TextInputAction.done,
              validator: (value) {
                final base = Validators.strongPassword(value);
                if (base != null) return base;
                if (value != _newController.text) {
                  return 'As senhas não coincidem';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSizes.xl),
            PrimaryButton(
              label: 'Atualizar senha',
              isLoading: profileState.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
