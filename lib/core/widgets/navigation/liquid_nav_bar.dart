import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_droplet.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_item.dart';

/// Barra de navegação inferior inspirada no iOS 26 (Liquid Glass) sem desfoque.
///
/// Permite tocar em uma aba ou arrastar a gota lateralmente entre as abas;
/// a troca de tela só ocorre quando o usuário solta o dedo sobre a aba escolhida.
/// Sem vibração (haptic feedback) durante o arraste ou na troca.
class LiquidNavBar extends StatefulWidget {
  const LiquidNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<LiquidNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<LiquidNavBar> createState() => _LiquidNavBarState();
}

class _LiquidNavBarState extends State<LiquidNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Posição normalizada da gota em índice contínuo [0.0 .. items.length - 1].
  double _dropletPosition = 0;
  bool _isDragging = false;
  double _stretchFactor = 0;

  @override
  void initState() {
    super.initState();
    _dropletPosition = widget.currentIndex.toDouble();
    _controller = AnimationController.unbounded(vsync: this)
      ..addListener(() {
        setState(() {
          _dropletPosition = _controller.value.clamp(
            0.0,
            (widget.items.length - 1).toDouble(),
          );
        });
      });
  }

  @override
  void didUpdateWidget(covariant LiquidNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && oldWidget.currentIndex != widget.currentIndex) {
      _animateToIndex(widget.currentIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateToIndex(int targetIndex, {double velocity = 0}) {
    final target = targetIndex.toDouble();
    const spring = SpringDescription(
      mass: 1.0,
      stiffness: 380.0,
      damping: 28.0,
    );
    final simulation = SpringSimulation(
      spring,
      _dropletPosition,
      target,
      velocity,
    );
    _controller.animateWith(simulation);
  }

  int get _highlightedIndex =>
      _dropletPosition.round().clamp(0, widget.items.length - 1);

  void _handleDragStart(DragStartDetails details, double slotWidth) {
    _controller.stop();
    final maxIndex = (widget.items.length - 1).toDouble();
    final pointerIndex =
        slotWidth > 0 ? ((details.localPosition.dx / slotWidth) - 0.5) : _dropletPosition;
    setState(() {
      _isDragging = true;
      _stretchFactor = 0;
      _dropletPosition = pointerIndex.clamp(0.0, maxIndex);
    });
  }

  void _handleDragUpdate(DragUpdateDetails details, double slotWidth) {
    if (slotWidth <= 0) return;
    final maxIndex = (widget.items.length - 1).toDouble();
    final nextPosition =
        ((details.localPosition.dx / slotWidth) - 0.5).clamp(0.0, maxIndex);
    final velocityRatio = (details.delta.dx.abs() / 18.0).clamp(0.0, 1.0);

    setState(() {
      _dropletPosition = nextPosition;
      _stretchFactor = velocityRatio;
    });
  }

  void _handleDragEnd(DragEndDetails details, double slotWidth) {
    final targetIndex = _highlightedIndex;
    final velocityInIndices =
        slotWidth > 0 ? (details.velocity.pixelsPerSecond.dx / slotWidth) : 0.0;

    setState(() {
      _isDragging = false;
      _stretchFactor = 0;
    });

    _animateToIndex(targetIndex, velocity: velocityInIndices.clamp(-6.0, 6.0));

    // Troca de aba somente ao soltar a gota na tela escolhida.
    if (targetIndex != widget.currentIndex) {
      widget.onTap(targetIndex);
    }
  }

  void _handleDragCancel() {
    setState(() {
      _isDragging = false;
      _stretchFactor = 0;
    });
    _animateToIndex(widget.currentIndex);
  }

  void _handleTapItem(int index) {
    _animateToIndex(index);
    if (index != widget.currentIndex) {
      widget.onTap(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final count = widget.items.length;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.lg,
        0,
        AppSizes.lg,
        math.max(bottomPadding, AppSizes.md),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Container(
            height: AppSizes.navBarHeight,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(AppSizes.radiusPill),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.95),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slotWidth = constraints.maxWidth / count;
                final dropletHeight = constraints.maxHeight;
                // Quase redonda quando cabe, adaptando-se em telas estreitas.
                final dropletWidth = math.min(slotWidth - 4, dropletHeight + 14);
                final dropletLeft = (_dropletPosition * slotWidth) +
                    ((slotWidth - dropletWidth) / 2);
                final activeIndex = _highlightedIndex;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (d) => _handleDragStart(d, slotWidth),
                  onHorizontalDragUpdate: (d) => _handleDragUpdate(d, slotWidth),
                  onHorizontalDragEnd: (d) => _handleDragEnd(d, slotWidth),
                  onHorizontalDragCancel: _handleDragCancel,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Positioned(
                        left: dropletLeft,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: LiquidNavDroplet(
                            width: dropletWidth,
                            height: dropletHeight,
                            stretchFactor: _stretchFactor,
                            isDragging: _isDragging,
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(count, (index) {
                          final item = widget.items[index];
                          final isSelected = index == activeIndex;
                          final color = isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary;

                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _handleTapItem(index),
                              child: SizedBox(
                                height: constraints.maxHeight,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isSelected ? item.activeIcon : item.icon,
                                      size: 22,
                                      color: color,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
