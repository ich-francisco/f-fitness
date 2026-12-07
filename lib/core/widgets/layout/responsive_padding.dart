import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';

/// Centraliza o conteúdo e limita a largura máxima em tablets/desktop.
class ResponsivePadding extends StatelessWidget {
  const ResponsivePadding({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSizes.lg),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
