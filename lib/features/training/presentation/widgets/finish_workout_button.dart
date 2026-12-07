import 'package:flutter/cupertino.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';

/// Botão para finalizar e registrar a lista de treino concluída.
class FinishWorkoutButton extends StatelessWidget {
  const FinishWorkoutButton({
    required this.isLoading,
    required this.onPressed,
    this.accentColor,
    super.key,
  });

  final bool isLoading;
  final VoidCallback onPressed;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: AppStrings.finishWorkout,
      icon: CupertinoIcons.checkmark_seal_fill,
      isLoading: isLoading,
      backgroundColor: accentColor,
      onPressed: onPressed,
    );
  }
}
