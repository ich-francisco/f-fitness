import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';

final RegExp _safeDataImageRegex = RegExp(
  r'^data:image/(png|jpeg|jpg|webp);base64,[A-Za-z0-9+/=]+$',
);

/// Resolve [ImageProvider] a partir de Data URI base64 seguro ou URL HTTPS.
ImageProvider<Object>? resolveProfileImage(String? photoUrl) {
  if (photoUrl == null || photoUrl.isEmpty) return null;
  if (photoUrl.startsWith('data:image/')) {
    if (photoUrl.length > 150000 || !_safeDataImageRegex.hasMatch(photoUrl)) {
      return null;
    }
    final idx = photoUrl.indexOf('base64,');
    if (idx != -1) {
      try {
        final bytes = base64Decode(photoUrl.substring(idx + 7));
        return MemoryImage(bytes);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
  final uri = Uri.tryParse(photoUrl);
  if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
    return NetworkImage(photoUrl);
  }
  return null;
}

/// Cabeçalho do perfil com avatar maior e centralizado, opção discreta de foto,
/// nome completo em negrito e e-mail centralizado abaixo.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.user,
    required this.onAvatarTap,
    required this.onEditPhotoTap,
    super.key,
  });

  final AppUser user;
  final VoidCallback onAvatarTap;
  final VoidCallback onEditPhotoTap;

  String get _initials {
    final parts = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'A';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final image = resolveProfileImage(user.photoUrl);

    return Column(
      children: [
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: onAvatarTap,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primaryLight,
                  backgroundImage: image,
                  child: image != null
                      ? null
                      : Text(
                          _initials,
                          style: AppTextStyles.largeTitle.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.separator, width: 1),
                  ),
                  elevation: 1,
                  child: InkWell(
                    onTap: onEditPhotoTap,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        CupertinoIcons.camera_fill,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.lg),
        Text(
          user.name,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSizes.xs),
        Text(
          user.email,
          style: AppTextStyles.subheadline.copyWith(
            color: AppColors.textMuted,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
