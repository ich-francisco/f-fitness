import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';

enum SocialProviderType { google, apple }

/// Botão para autenticação social com Google ou Apple.
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    required this.provider,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final SocialProviderType provider;
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isApple = provider == SocialProviderType.apple;
    final bg = isApple ? AppColors.textPrimary : AppColors.surface;
    final fg = isApple ? AppColors.textOnPrimary : AppColors.textPrimary;

    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          side: BorderSide(
            color: isApple ? AppColors.textPrimary : AppColors.separator,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
        ),
        child: isLoading
            ? CupertinoActivityIndicator(color: fg, radius: 10)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SocialBadge(provider: provider),
                  const SizedBox(width: AppSizes.md),
                  Flexible(
                    child: Text(
                      label,
                      style: AppTextStyles.button.copyWith(color: fg),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SocialBadge extends StatelessWidget {
  const _SocialBadge({required this.provider});
  final SocialProviderType provider;

  @override
  Widget build(BuildContext context) {
    if (provider == SocialProviderType.apple) {
      return const Icon(Icons.apple, size: 22, color: AppColors.textOnPrimary);
    }
    return const SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = size.width * 0.21;
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    double deg(double d) => d * math.pi / 180;

    // Vermelho (topo)
    canvas.drawArc(rect, deg(-145), deg(105), false, arcPaint(const Color(0xFFEA4335)));
    // Amarelo (esquerda)
    canvas.drawArc(rect, deg(145), deg(70), false, arcPaint(const Color(0xFFFBBC05)));
    // Verde (base)
    canvas.drawArc(rect, deg(40), deg(105), false, arcPaint(const Color(0xFF34A853)));
    // Azul (direita + barra horizontal do G)
    canvas.drawArc(rect, deg(-5), deg(45), false, arcPaint(const Color(0xFF4285F4)));

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - stroke * 0.45,
        radius + stroke * 0.45,
        stroke * 0.9,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
