import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

/// Barra de topo inspirada no Large Title do iOS, com seta de voltar azul.
class LargeTitleAppBar extends StatelessWidget {
  const LargeTitleAppBar({
    required this.title,
    this.actions,
    this.showBackButton = false,
    super.key,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 96,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: showBackButton
          ? IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(
                CupertinoIcons.chevron_back,
                color: AppColors.primary,
                size: 26,
              ),
            )
          : null,
      actions: actions,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsetsDirectional.only(
          start: showBackButton ? 48 : AppSizes.lg,
          end: AppSizes.lg,
          bottom: AppSizes.sm,
        ),
        title: Text(
          title,
          style: AppTextStyles.title.copyWith(fontSize: 20),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
