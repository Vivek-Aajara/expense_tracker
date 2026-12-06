import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';
import 'bouncy_tap.dart';

/// Classic circular Sun / Moon Theme Toggle Button with 360-degree elastic rotation animation.
class SunMoonToggle extends StatefulWidget {
  const SunMoonToggle({super.key});

  @override
  State<SunMoonToggle> createState() => _SunMoonToggleState();
}

class _SunMoonToggleState extends State<SunMoonToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: math.pi * 2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.mediumImpact();
    _controller.forward(from: 0.0);
    context.read<ThemeProvider>().toggleTheme();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return BouncyTap(
      onTap: _handleTap,
      scaleDown: 0.88,
      child: AnimatedBuilder(
        animation: _rotationAnimation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _rotationAnimation.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isDark ? const Color(0xFF1E293B) : const Color(0xFFFEF3C7),
                boxShadow: [
                  BoxShadow(
                    color: (isDark
                            ? const Color(0xFF06B6D4)
                            : const Color(0xFFF59E0B))
                        .withValues(alpha: 0.35),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState: isDark
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: const Icon(
                  Icons.nightlight_round,
                  color: Color(0xFF06B6D4), // Cyan Crescent
                  size: 20,
                ),
                secondChild: const Icon(
                  Icons.wb_sunny_rounded,
                  color: Color(0xFFF59E0B), // Radiant Amber Sun
                  size: 20,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
