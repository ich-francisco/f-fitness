import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:f_fitness/core/widgets/inputs/number_stepper_field.dart';

class ExerciseConfigResult {
  const ExerciseConfigResult({
    required this.loadKg,
    required this.sets,
    required this.reps,
  });

  final double loadKg;
  final int sets;
  final int reps;
}

/// Bottom sheet para configurar carga (kg), séries e repetições de um exercício.
class ExerciseConfigSheet extends StatefulWidget {
  const ExerciseConfigSheet({
    required this.exerciseName,
    this.muscleLabel,
    this.initialLoadKg = 10,
    this.initialSets = 3,
    this.initialReps = 12,
    this.confirmLabel = 'Adicionar à ficha',
    super.key,
  });

  final String exerciseName;
  final String? muscleLabel;
  final double initialLoadKg;
  final int initialSets;
  final int initialReps;
  final String confirmLabel;

  static Future<ExerciseConfigResult?> show(
    BuildContext context, {
    required String exerciseName,
    String? muscleLabel,
    double initialLoadKg = 10,
    int initialSets = 3,
    int initialReps = 12,
    String confirmLabel = 'Adicionar à ficha',
  }) {
    return showModalBottomSheet<ExerciseConfigResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      builder: (_) => ExerciseConfigSheet(
        exerciseName: exerciseName,
        muscleLabel: muscleLabel,
        initialLoadKg: initialLoadKg,
        initialSets: initialSets,
        initialReps: initialReps,
        confirmLabel: confirmLabel,
      ),
    );
  }

  @override
  State<ExerciseConfigSheet> createState() => _ExerciseConfigSheetState();
}

class _ExerciseConfigSheetState extends State<ExerciseConfigSheet> {
  late final TextEditingController _loadController;
  late final TextEditingController _setsController;
  late final TextEditingController _repsController;

  double? _parsedLoad;
  int? _parsedSets;
  int? _parsedReps;

  String? _loadError;
  String? _setsError;
  String? _repsError;

  @override
  void initState() {
    super.initState();
    _parsedLoad = widget.initialLoadKg;
    _parsedSets = widget.initialSets;
    _parsedReps = widget.initialReps;

    _loadController = TextEditingController(text: _formatLoad(widget.initialLoadKg));
    _setsController = TextEditingController(text: '${widget.initialSets}');
    _repsController = TextEditingController(text: '${widget.initialReps}');
  }

  @override
  void dispose() {
    _loadController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  String _formatLoad(double value) {
    final isWhole = value == value.truncateToDouble();
    return isWhole ? value.toInt().toString() : value.toStringAsFixed(1);
  }

  void _onLoadChanged(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    final value = double.tryParse(normalized);
    setState(() {
      if (value == null || value < 0 || value > 1000) {
        _parsedLoad = null;
        _loadError = 'Informe um peso válido entre 0 e 1000 kg';
      } else {
        _parsedLoad = value;
        _loadError = null;
      }
    });
  }

  void _onSetsChanged(String raw) {
    final value = int.tryParse(raw.trim());
    setState(() {
      if (value == null || value < 1 || value > 50) {
        _parsedSets = null;
        _setsError = 'Informe entre 1 e 50 séries';
      } else {
        _parsedSets = value;
        _setsError = null;
      }
    });
  }

  void _onRepsChanged(String raw) {
    final value = int.tryParse(raw.trim());
    setState(() {
      if (value == null || value < 1 || value > 500) {
        _parsedReps = null;
        _repsError = 'Informe entre 1 e 500 repetições';
      } else {
        _parsedReps = value;
        _repsError = null;
      }
    });
  }

  void _stepLoad(double delta) {
    final current = _parsedLoad ?? 0;
    final next = (current + delta).clamp(0.0, 1000.0);
    _loadController.text = _formatLoad(next);
    _onLoadChanged(_loadController.text);
  }

  void _stepSets(int delta) {
    final current = _parsedSets ?? 1;
    final next = (current + delta).clamp(1, 50);
    _setsController.text = '$next';
    _onSetsChanged(_setsController.text);
  }

  void _stepReps(int delta) {
    final current = _parsedReps ?? 1;
    final next = (current + delta).clamp(1, 500);
    _repsController.text = '$next';
    _onRepsChanged(_repsController.text);
  }

  void _submit() {
    _onLoadChanged(_loadController.text);
    _onSetsChanged(_setsController.text);
    _onRepsChanged(_repsController.text);

    if (_parsedLoad == null || _parsedSets == null || _parsedReps == null) {
      return;
    }

    Navigator.of(context).pop(
      ExerciseConfigResult(
        loadKg: _parsedLoad!,
        sets: _parsedSets!,
        reps: _parsedReps!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final hasAnyError =
        _loadError != null || _setsError != null || _repsError != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.lg,
          AppSizes.md,
          AppSizes.lg,
          AppSizes.lg + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Text(widget.exerciseName, style: AppTextStyles.title),
              if (widget.muscleLabel != null && widget.muscleLabel!.isNotEmpty) ...[
                const SizedBox(height: AppSizes.xs),
                Text(widget.muscleLabel!, style: AppTextStyles.subheadline),
              ],
              const SizedBox(height: AppSizes.xl),
              NumberStepperField(
                label: 'Carga (kg)',
                controller: _loadController,
                unitSuffix: ' kg',
                allowDecimal: true,
                errorText: _loadError,
                canDecrement: (_parsedLoad ?? 0) >= 1,
                canIncrement: (_parsedLoad ?? 0) < 1000,
                onChanged: _onLoadChanged,
                onDecrement: () => _stepLoad(-1),
                onIncrement: () => _stepLoad(1),
              ),
              const SizedBox(height: AppSizes.md),
              NumberStepperField(
                label: 'Séries',
                controller: _setsController,
                errorText: _setsError,
                canDecrement: (_parsedSets ?? 1) > 1,
                canIncrement: (_parsedSets ?? 1) < 50,
                onChanged: _onSetsChanged,
                onDecrement: () => _stepSets(-1),
                onIncrement: () => _stepSets(1),
              ),
              const SizedBox(height: AppSizes.md),
              NumberStepperField(
                label: 'Repetições',
                controller: _repsController,
                errorText: _repsError,
                canDecrement: (_parsedReps ?? 1) > 1,
                canIncrement: (_parsedReps ?? 1) < 500,
                onChanged: _onRepsChanged,
                onDecrement: () => _stepReps(-1),
                onIncrement: () => _stepReps(1),
              ),
              const SizedBox(height: AppSizes.xl),
              PrimaryButton(
                label: widget.confirmLabel,
                onPressed: hasAnyError ? null : _submit,
              ),
              const SizedBox(height: AppSizes.sm),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  AppStrings.cancel,
                  style: AppTextStyles.callout.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
