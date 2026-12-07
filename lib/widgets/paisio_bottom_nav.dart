import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'bouncy_tap.dart';

class PaisioNavTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isAddButton;

  const PaisioNavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.isAddButton = false,
  });
}

/// Floating iOS Dynamic Glass bottom navigation dock with touch-scale spring physics,
/// liquid water drop Add transaction button, active capsule pill indicators, and Day/Night contrast.
class PaisioBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAddTap;
  final List<PaisioNavTab> tabs;

  const PaisioBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
    required this.tabs,
  });

  @override
  State<PaisioBottomNavBar> createState() => _PaisioBottomNavBarState();
}

class _PaisioBottomNavBarState extends State<PaisioBottomNavBar> {
  bool _isTouched = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isTouched = true),
      onTapUp: (_) => setState(() => _isTouched = false),
      onTapCancel: () => setState(() => _isTouched = false),
      child: AnimatedScale(
        scale: _isTouched ? 1.025 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: Container(
          color: Colors.transparent,
          padding: EdgeInsets.fromLTRB(
              12, 0, 12, bottomInset > 0 ? bottomInset + 4 : 10),
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0C1327).withOpacity(0.82)
                        : Colors.white.withOpacity(0.86),
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(_isTouched ? 0.25 : 0.16)
                          : Colors.white.withOpacity(0.95),
                      width: _isTouched ? 1.4 : 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? Colors.black : const Color(0xFF0F172A))
                            .withOpacity(isDark
                                ? (_isTouched ? 0.58 : 0.45)
                                : (_isTouched ? 0.18 : 0.12)),
                        blurRadius: _isTouched ? 32 : 26,
                        spreadRadius: -2,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: List.generate(widget.tabs.length, (i) {
                      final tab = widget.tabs[i];

                      if (tab.isAddButton) {
                        return Expanded(
                          child: Center(
                            child: _WaterDropButton(
                              onTap: widget.onAddTap,
                              isDark: isDark,
                              accent: accent,
                            ),
                          ),
                        );
                      }

                      final selected = i == widget.currentIndex;
                      final activeColor = accent;
                      final inactiveColor = isDark
                          ? const Color(0xFF8B99B8)
                          : const Color(0xFF64748B);

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i != widget.currentIndex) {
                              HapticFeedback.lightImpact();
                              widget.onTap(i);
                            }
                          },
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutBack,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 2, vertical: 4),
                              padding: EdgeInsets.symmetric(
                                horizontal: selected ? 10 : 6,
                                vertical: selected ? 8 : 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? accent.withOpacity(isDark ? 0.22 : 0.12)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: selected
                                      ? accent.withOpacity(isDark ? 0.45 : 0.28)
                                      : Colors.transparent,
                                  width: 1.2,
                                ),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: accent.withOpacity(
                                              isDark ? 0.25 : 0.12),
                                          blurRadius: 12,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedScale(
                                    scale: selected ? 1.18 : 1.0,
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutBack,
                                    child: Icon(
                                      selected ? tab.activeIcon : tab.icon,
                                      size: 20,
                                      color:
                                          selected ? activeColor : inactiveColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      tab.label,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        letterSpacing: -0.1,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: selected
                                            ? activeColor
                                            : inactiveColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Liquid Water Drop Action Button with glowing radial aura and droplet physics.
class _WaterDropButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isDark;
  final Color accent;

  const _WaterDropButton({
    required this.onTap,
    required this.isDark,
    required this.accent,
  });

  @override
  State<_WaterDropButton> createState() => _WaterDropButtonState();
}

class _WaterDropButtonState extends State<_WaterDropButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.secondary;

    return BouncyTap(
      enableHaptic: true,
      scaleDown: 0.86,
      onTap: () {
        HapticFeedback.mediumImpact();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulseValue = _pulseController.value;

          return Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(26),
                topRight: Radius.circular(26),
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(8),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.isDark
                    ? [
                        widget.accent,
                        secondary,
                        widget.accent.withOpacity(0.85),
                      ]
                    : [
                        const Color(0xFF0F172A),
                        widget.accent,
                        secondary,
                      ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.50 + pulseValue * 0.25),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.accent.withOpacity(0.40 + pulseValue * 0.20),
                  blurRadius: 14 + pulseValue * 6,
                  spreadRadius: pulseValue * 2,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.water_drop_rounded,
                  size: 30,
                  color: Colors.white.withOpacity(0.25),
                ),
                const Icon(
                  Icons.add_rounded,
                  size: 26,
                  color: Colors.white,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
