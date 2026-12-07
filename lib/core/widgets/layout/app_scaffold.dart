import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/widgets/layout/responsive_padding.dart';

/// Scaffold base com fundo branco gelo (#F2F2F7), SafeArea e largura responsiva.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    this.title,
    this.actions,
    this.showBackButton = false,
    this.hasBottomNav = false,
    this.scrollable = true,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSizes.lg,
      vertical: AppSizes.md,
    ),
    this.floatingActionButton,
    super.key,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool hasBottomNav;
  final bool scrollable;
  final EdgeInsetsGeometry padding;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final bottomInset = hasBottomNav ? AppSizes.navBarBottomClearance : AppSizes.xl;

    final content = ResponsivePadding(
      padding: padding.add(EdgeInsets.only(bottom: bottomInset)),
      child: body,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: floatingActionButton,
      appBar: title != null
          ? AppBar(
              title: Text(title!),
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
            )
          : null,
      body: SafeArea(
        bottom: !hasBottomNav,
        child: scrollable ? SingleChildScrollView(child: content) : content,
      ),
    );
  }
}
