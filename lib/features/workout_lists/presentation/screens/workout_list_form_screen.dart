import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/utils/validators.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';
import 'package:f_fitness/core/widgets/buttons/secondary_button.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/inputs/app_text_field.dart';
import 'package:f_fitness/core/widgets/layout/app_scaffold.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_exercise.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_list_form_controller.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/color_picker_row.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/exercise_config_sheet.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/exercise_row.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/exercise_search_sheet.dart';

/// TELA 5.1 - ADICIONAR / EDITAR LISTA DE TREINO
class WorkoutListFormScreen extends ConsumerStatefulWidget {
  const WorkoutListFormScreen({this.listId, super.key});

  final String? listId;

  @override
  ConsumerState<WorkoutListFormScreen> createState() =>
      _WorkoutListFormScreenState();
}

class _WorkoutListFormScreenState extends ConsumerState<WorkoutListFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    final listId = widget.listId;
    final notifier = ref.read(workoutListFormControllerProvider.notifier);

    if (listId == null) {
      final count = ref.read(workoutListsProvider).asData?.value.length ?? 0;
      notifier.initForCreate(nextOrder: count);
      if (mounted) setState(() => _initialized = true);
      return;
    }

    final existing = await ref.read(workoutListDetailProvider(listId).future);
    if (!mounted) return;
    if (existing != null) {
      notifier.initFromList(existing);
      _nameController.text = existing.name;
    } else {
      notifier.initForCreate();
    }
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addExerciseFlow() async {
    final selected = await ExerciseSearchSheet.show(context);
    if (selected == null || !mounted) return;

    final config = await ExerciseConfigSheet.show(
      context,
      exerciseName: selected.name,
      muscleLabel: selected.muscle.isNotEmpty
          ? '${selected.muscleGroup} · ${selected.muscle}'
          : selected.muscleGroup,
    );
    if (config == null || !mounted) return;

    ref
        .read(workoutListFormControllerProvider.notifier)
        .addExercise(
          selected,
          loadKg: config.loadKg,
          sets: config.sets,
          reps: config.reps,
        );
  }

  Future<void> _editExerciseFlow(WorkoutExercise item) async {
    final config = await ExerciseConfigSheet.show(
      context,
      exerciseName: item.name,
      muscleLabel: item.muscle.isNotEmpty
          ? '${item.muscleGroup} · ${item.muscle}'
          : item.muscleGroup,
      initialLoadKg: item.loadKg,
      initialSets: item.sets,
      initialReps: item.reps,
      confirmLabel: 'Atualizar exercício',
    );
    if (config == null || !mounted) return;

    ref
        .read(workoutListFormControllerProvider.notifier)
        .updateExercise(
          item.id,
          loadKg: config.loadKg,
          sets: config.sets,
          reps: config.reps,
        );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final controller = ref.read(workoutListFormControllerProvider.notifier);
    controller.setName(_nameController.text);
    final ok = await controller.save();
    if (!mounted) return;

    if (ok) {
      AppDialogs.showSnackBar(
        context,
        widget.listId == null
            ? 'Ficha criada com sucesso!'
            : 'Ficha atualizada com sucesso!',
      );
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(workoutListFormControllerProvider);
    final isEditing = widget.listId != null;

    ref.listen<WorkoutListFormState>(workoutListFormControllerProvider, (
      prev,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        AppDialogs.showSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    if (!_initialized) {
      return AppScaffold(
        title: isEditing ? AppStrings.editListTitle : AppStrings.newListTitle,
        showBackButton: true,
        scrollable: false,
        body: const LoadingView(),
      );
    }

    final accent = Color(formState.colorValue);

    return AppScaffold(
      title: isEditing ? AppStrings.editListTitle : AppStrings.newListTitle,
      showBackButton: true,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Nome da lista',
              hint: 'Ex.: Treino A, Treino Push...',
              controller: _nameController,
              maxLength: 60,
              textInputAction: TextInputAction.done,
              validator: (v) => Validators.required(
                v,
                message: 'Digite um nome para a ficha',
              ),
              onChanged: (v) => ref
                  .read(workoutListFormControllerProvider.notifier)
                  .setName(v),
            ),
            const SizedBox(height: AppSizes.xl),
            ColorPickerRow(
              selectedColorValue: formState.colorValue,
              onSelect: (color) => ref
                  .read(workoutListFormControllerProvider.notifier)
                  .setColor(color),
            ),
            const SizedBox(height: AppSizes.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Exercícios (${formState.exercises.length})',
                    style: AppTextStyles.headline,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addExerciseFlow,
                  icon: const Icon(
                    CupertinoIcons.add_circled,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  label: Text(
                    'Adicionar',
                    style: AppTextStyles.callout.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            if (formState.exercises.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppSizes.xl),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  border: Border.all(color: AppColors.separator),
                ),
                child: Column(
                  children: [
                    const Icon(
                      CupertinoIcons.search,
                      color: AppColors.primary,
                      size: 32,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    const Text(
                      'Nenhum exercício adicionado ainda',
                      style: AppTextStyles.headline,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSizes.xs),
                    const Text(
                      'Pesquise exercícios pelo nome e defina carga, séries e repetições.',
                      style: AppTextStyles.subheadline,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSizes.lg),
                    SecondaryButton(
                      label: 'Pesquisar exercício',
                      icon: CupertinoIcons.add,
                      onPressed: _addExerciseFlow,
                    ),
                  ],
                ),
              )
            else ...[
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: formState.exercises.length,
                onReorderItem: (oldIndex, newIndex) => ref
                    .read(workoutListFormControllerProvider.notifier)
                    .reorderExercises(oldIndex, newIndex),
                itemBuilder: (context, index) {
                  final item = formState.exercises[index];
                  return Padding(
                    key: ValueKey(item.id),
                    padding: const EdgeInsets.only(bottom: AppSizes.md),
                    child: ExerciseRow(
                      exercise: item,
                      accentColor: accent,
                      dragIndex: index,
                      onEdit: () => _editExerciseFlow(item),
                      onRemove: () => ref
                          .read(workoutListFormControllerProvider.notifier)
                          .removeExercise(item.id),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSizes.sm),
              SecondaryButton(
                label: 'Adicionar outro exercício',
                icon: CupertinoIcons.add,
                onPressed: _addExerciseFlow,
              ),
            ],
            if (formState.exercises.isNotEmpty) ...[
              const SizedBox(height: AppSizes.xl),
              PrimaryButton(
                label: AppStrings.save,
                isLoading: formState.isSaving,
                onPressed: _save,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
