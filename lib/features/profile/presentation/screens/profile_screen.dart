import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/widgets/cards/grouped_section.dart';
import 'package:f_fitness/core/widgets/feedback/app_dialogs.dart';
import 'package:f_fitness/core/widgets/feedback/loading_view.dart';
import 'package:f_fitness/core/widgets/layout/responsive_padding.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_controller.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/profile/presentation/providers/profile_controller.dart';
import 'package:f_fitness/features/profile/presentation/screens/photo_crop_screen.dart';
import 'package:f_fitness/features/profile/presentation/widgets/photo_viewer_dialog.dart';
import 'package:f_fitness/features/profile/presentation/widgets/profile_header.dart';
import 'package:f_fitness/features/profile/presentation/widgets/profile_menu_tile.dart';

enum _PhotoAction { gallery, remove }

/// TELA 8 - PERFIL
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _handleAvatarTap(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) {
    final image = resolveProfileImage(user.photoUrl);
    if (image != null) {
      PhotoViewerDialog.show(context, imageProvider: image);
    } else {
      _handleEditPhotoTap(context, ref, user);
    }
  }

  Future<void> _handleEditPhotoTap(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    final hasPhoto = user.photoUrl != null && user.photoUrl!.isNotEmpty;
    final action = await AppDialogs.showActionSheet<_PhotoAction>(
      context,
      title: 'Foto de perfil',
      actions: [
        AppSheetAction(
          value: _PhotoAction.gallery,
          label: hasPhoto ? 'Alterar foto da galeria' : 'Escolher da galeria',
          icon: CupertinoIcons.photo,
        ),
        if (hasPhoto)
          const AppSheetAction(
            value: _PhotoAction.remove,
            label: 'Remover foto',
            icon: CupertinoIcons.trash,
            isDestructive: true,
          ),
      ],
    );

    if (action == null || !context.mounted) return;

    if (action == _PhotoAction.remove) {
      final ok = await ref
          .read(profileControllerProvider.notifier)
          .updatePhoto(null);
      if (ok && context.mounted) {
        AppDialogs.showSnackBar(context, 'Foto removida.');
      }
      return;
    }

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null || !context.mounted) return;

      final fileSize = await picked.length();
      if (fileSize > 8 * 1024 * 1024) {
        if (context.mounted) {
          AppDialogs.showSnackBar(
            context,
            'A imagem selecionada é muito grande (máx. 8 MB).',
            isError: true,
          );
        }
        return;
      }

      final rawBytes = await picked.readAsBytes();
      if (!context.mounted) return;

      final croppedBytes = await PhotoCropScreen.show(
        context,
        imageBytes: rawBytes,
      );
      if (croppedBytes == null || !context.mounted) return;

      final dataUri = 'data:image/png;base64,${base64Encode(croppedBytes)}';
      if (dataUri.length > 150000) {
        AppDialogs.showSnackBar(
          context,
          'A foto recortada excedeu o tamanho máximo permitido.',
          isError: true,
        );
        return;
      }
      final ok = await ref
          .read(profileControllerProvider.notifier)
          .updatePhoto(dataUri);
      if (ok && context.mounted) {
        AppDialogs.showSnackBar(context, 'Foto atualizada.');
      }
    } catch (_) {
      if (context.mounted) {
        AppDialogs.showSnackBar(
          context,
          'Não foi possível acessar a galeria.',
          isError: true,
        );
      }
    }
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: AppStrings.signOut,
      message: 'Deseja sair da sua conta?',
      confirmLabel: 'Sair',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    ref.listen<ProfileActionState>(profileControllerProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        AppDialogs.showSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.profileTitle),
      ),
      body: SafeArea(
        bottom: false,
        child: user == null
            ? const LoadingView()
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.lg,
                  AppSizes.lg,
                  AppSizes.navBarBottomClearance,
                ),
                children: [
                  ResponsivePadding(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProfileHeader(
                          user: user,
                          onAvatarTap: () =>
                              _handleAvatarTap(context, ref, user),
                          onEditPhotoTap: () =>
                              _handleEditPhotoTap(context, ref, user),
                        ),
                        const SizedBox(height: AppSizes.xl),
                        GroupedSection(
                          children: [
                            ProfileMenuTile(
                              icon: CupertinoIcons.person_crop_circle,
                              label: 'Editar dados',
                              onTap: () =>
                                  context.pushNamed(RouteNames.profileEdit),
                            ),
                            if (user.provider == AuthProviderType.password)
                              ProfileMenuTile(
                                icon: CupertinoIcons.lock,
                                label: 'Alterar senha',
                                onTap: () => context
                                    .pushNamed(RouteNames.changePassword),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.xl),
                        GroupedSection(
                          children: [
                            ProfileMenuTile(
                              icon: CupertinoIcons.square_arrow_right,
                              label: AppStrings.signOut,
                              isDestructive: true,
                              onTap: () => _confirmSignOut(context, ref),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
