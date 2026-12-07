import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/providers/core_providers.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/feedback/empty_state.dart';
import 'package:f_fitness/core/widgets/feedback/error_view.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/feedback/offline_banner.dart';
import 'package:f_fitness/core/widgets/layout/responsive_padding.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/workout_lists/domain/entities/workout_list.dart';
import 'package:f_fitness/features/workout_lists/presentation/providers/workout_lists_provider.dart';
import 'package:f_fitness/features/workout_lists/presentation/widgets/workout_list_tile.dart';

/// TELA 5 - LISTA DE TREINO
class WorkoutListsScreen extends ConsumerWidget {
  const WorkoutListsScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    WorkoutList list,
  ) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Excluir ficha',
      message: 'Deseja excluir "${list.name}"? Esta ação não pode ser desfeita.',
      confirmLabel: AppStrings.delete,
      isDestructive: true,
    );
    if (!confirmed) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final result = await ref.read(deleteWorkoutListUseCaseProvider)(
      user.uid,
      list.id,
    );
    if (!context.mounted) return;
    result.when(
      success: (_) => AppDialogs.showSnackBar(context, 'Ficha excluída.'),
      error: (f) => AppDialogs.showSnackBar(context, f.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(workoutListsProvider);
    final isOnline = ref.watch(isOnlineProvider).asData?.value ?? true;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.workoutListsTitle),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (!isOnline)
              const ResponsivePadding(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.sm,
                  AppSizes.lg,
                  0,
                ),
                child: OfflineBanner(),
              ),
            Expanded(
              child: listsAsync.when(
                loading: () => const LoadingView(),
                error: (err, _) => ErrorView(
                  message: AppStrings.genericError,
                  onRetry: () => ref.invalidate(workoutListsProvider),
                ),
                data: (lists) {
                  if (lists.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSizes.navBarBottomClearance,
                      ),
                      child: EmptyState(
                        icon: CupertinoIcons.list_bullet,
                        title: AppStrings.emptyListsTitle,
                        message: AppStrings.emptyListsMessage,
                        actionLabel: AppStrings.createListButton,
                        onAction: () => context.pushNamed(RouteNames.listNew),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.lg,
                      AppSizes.md,
                      AppSizes.lg,
                      AppSizes.navBarBottomClearance,
                    ),
                    itemCount: lists.length + 1,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSizes.md),
                    itemBuilder: (context, index) {
                      if (index == lists.length) {
                        return ResponsivePadding(
                          padding: EdgeInsets.zero,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.pushNamed(RouteNames.listNew),
                            icon: const Icon(
                              CupertinoIcons.add,
                              color: AppColors.primary,
                            ),
                            label: Text(
                              'Criar nova ficha',
                              style: AppTextStyles.button.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              backgroundColor: AppColors.surface,
                              side: BorderSide(
                                color: AppColors.primary.withValues(alpha: 0.35),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusLg),
                              ),
                            ),
                          ),
                        );
                      }

                      final list = lists[index];
                      return ResponsivePadding(
                        padding: EdgeInsets.zero,
                        child: WorkoutListTile(
                          list: list,
                          onTap: () => context.pushNamed(
                            RouteNames.listDetail,
                            pathParameters: {'id': list.id},
                          ),
                          onEdit: () => context.pushNamed(
                            RouteNames.listEdit,
                            pathParameters: {'id': list.id},
                          ),
                          onDelete: () => _confirmDelete(context, ref, list),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
