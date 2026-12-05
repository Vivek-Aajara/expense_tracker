import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final Border? border;
  final VoidCallback? onTap;
  final bool enableBlur;
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24.0,
    this.color,
    this.border,
    this.onTap,
    this.enableBlur = true,
    this.blurSigma = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    bool isLowEnd = false;
    try {
      isLowEnd = context.watch<ThemeProvider>().isLowEndMode;
    } catch (_) {}

    final shouldBlur = enableBlur && !isLowEnd;

    final baseColor = color ??
        (isDark
            ? const Color(0xFF10172A).withOpacity(shouldBlur ? 0.62 : 0.88)
            : Colors.white.withOpacity(shouldBlur ? 0.70 : 0.94));

    final glassBorder = border ??
        Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.14)
              : Colors.white.withOpacity(0.92),
          width: 1.1,
        );

    final decoration = BoxDecoration(
      color: color != null ? baseColor : null,
      gradient: color == null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF17203B).withOpacity(
                          shouldBlur ? 0.65 : 0.92),
                      const Color(0xFF0C1224).withOpacity(
                          shouldBlur ? 0.58 : 0.86),
                    ]
                  : [
                      Colors.white.withOpacity(shouldBlur ? 0.78 : 0.96),
                      const Color(0xFFF1F5FD).withOpacity(
                          shouldBlur ? 0.62 : 0.88),
                    ],
            )
          : null,
      borderRadius: BorderRadius.circular(borderRadius),
      border: glassBorder,
      boxShadow: [
        BoxShadow(
          color: (isDark ? Colors.black : const Color(0xFF0F172A))
              .withOpacity(isDark ? 0.35 : 0.08),
          blurRadius: isDark ? 22 : 18,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
      ],
    );

    Widget content = Padding(
      padding: padding ?? const EdgeInsets.all(20),
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: content,
        ),
      );
    }

    Widget surface = Container(
      decoration: decoration,
      child: content,
    );

    if (shouldBlur) {
      surface = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: surface,
        ),
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: surface);
    }
    return surface;
  }
}
