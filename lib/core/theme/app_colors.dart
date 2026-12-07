import 'package:flutter/material.dart';

/// Paleta de cores do F Fitness inspirada no iOS.
abstract final class AppColors {
  // Principais
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0x1F2563EB); // 12% para destaques e gota
  static const Color primaryPressed = Color(0xFF1D4ED8);

  // Fundos e superfícies
  static const Color background = Color(0xFFF2F2F7); // Branco gelo iOS
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFE5E5EA);
  static const Color inputFill = Color(0xFFFFFFFF);

  // Textos (cinza escuro para leitura confortável)
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textBody = Color(0xFF3A3A3C);
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Bordas e divisores
  static const Color separator = Color(0xFFE5E5EA);
  static const Color border = Color(0xFFD1D1D6);

  // Semânticas
  static const Color error = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);

  // Cores disponíveis para as listas de treino (padrão iOS)
  static const List<Color> workoutColors = [
    Color(0xFF2563EB), // Azul (padrão)
    Color(0xFF5856D6), // Índigo
    Color(0xFFAF52DE), // Roxo
    Color(0xFFFF2D55), // Rosa
    Color(0xFFFF3B30), // Vermelho
    Color(0xFFFF9500), // Laranja
    Color(0xFFFFCC00), // Amarelo
    Color(0xFF34C759), // Verde
    Color(0xFF00C7BE), // Teal
    Color(0xFF636366), // Cinza
  ];
}
