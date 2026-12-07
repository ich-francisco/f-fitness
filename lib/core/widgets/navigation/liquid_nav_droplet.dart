import 'package:flutter/material.dart';
import 'package:f_fitness/core/theme/app_colors.dart';

/// Gota deslizante quase redonda no estilo Liquid Glass (sem blur),
/// com leve deformação horizontal proporcional à velocidade do arraste.
class LiquidNavDroplet extends StatelessWidget {
  const LiquidNavDroplet({
    required this.width,
    required this.height,
    required this.stretchFactor,
    required this.isDragging,
    super.key,
  });

  final double width;
  final double height;

  /// Valor de 0.0 (repouso) a 1.0 (arraste rápido) para o efeito líquido.
  final double stretchFactor;
  final bool isDragging;

  @override
  Widget build(BuildContext context) {
    final scaleX = 1.0 + (stretchFactor * 0.16) + (isDragging ? 0.05 : 0.0);
    final scaleY = 1.0 - (stretchFactor * 0.07) + (isDragging ? 0.04 : 0.0);

    return Transform.scale(
      scaleX: scaleX,
      scaleY: scaleY,
      child: Container(
        width: width,
        height: height,
        decoration: ShapeDecoration(
          color: AppColors.primaryLight,
          shape: const StadiumBorder(
            side: BorderSide(
              color: Color(0x332563EB),
              width: 1,
            ),
          ),
          shadows: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: isDragging ? 0.16 : 0.08),
              blurRadius: isDragging ? 14 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
      ),
    );
  }
}
