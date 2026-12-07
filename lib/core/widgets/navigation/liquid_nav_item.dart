import 'package:flutter/material.dart';

/// Definição de um item (aba) da LiquidNavBar.
class LiquidNavItemData {
  const LiquidNavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
