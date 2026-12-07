import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/utils/validators.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/inputs/app_text_field.dart';
import 'package:f_fitness/core/widgets/layout/app_scaffold.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/profile/presentation/providers/profile_controller.dart';

/// Tela para editar os dados do perfil (nome completo).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(profileControllerProvider.notifier)
        .updateName(_nameController.text);
    if (!mounted) return;
    if (ok) {
      AppDialogs.showSnackBar(context, 'Dados atualizados com sucesso!');
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileState = ref.watch(profileControllerProvider);

    ref.listen<ProfileActionState>(profileControllerProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        AppDialogs.showSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return AppScaffold(
      title: 'Editar dados',
      showBackButton: true,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: AppStrings.fullNameLabel,
              hint: AppStrings.fullNameHint,
              controller: _nameController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.done,
              prefixIcon: CupertinoIcons.person,
              validator: Validators.fullName,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: AppSizes.lg),
            AppTextField(
              label: AppStrings.emailLabel,
              controller: TextEditingController(text: user?.email ?? ''),
              enabled: false,
              prefixIcon: CupertinoIcons.mail,
            ),
            const SizedBox(height: AppSizes.xl),
            PrimaryButton(
              label: AppStrings.save,
              isLoading: profileState.isLoading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
