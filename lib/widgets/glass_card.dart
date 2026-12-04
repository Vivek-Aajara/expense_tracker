import 'dart:ui';
import 'package:flutter/material.dart';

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
    this.borderRadius = 22.0,
    this.color,
    this.border,
    this.onTap,
    this.enableBlur = false,
    this.blurSigma = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = color ??
        (isDark
            ? const Color(0xFF12182B).withValues(alpha: enableBlur ? 0.68 : 0.80)
            : Colors.white.withValues(alpha: enableBlur ? 0.72 : 0.84));

    final glassBorder = border ??
        Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.11)
              : Colors.white.withValues(alpha: 0.88),
          width: 1.0,
        );

    final decoration = BoxDecoration(
      color: color != null ? baseColor : null,
      gradient: color == null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF182039).withValues(
                          alpha: enableBlur ? 0.72 : 0.84),
                      const Color(0xFF0E1426).withValues(
                          alpha: enableBlur ? 0.68 : 0.78),
                    ]
                  : [
                      Colors.white.withValues(alpha: enableBlur ? 0.84 : 0.92),
                      const Color(0xFFF4F7FD).withValues(
                          alpha: enableBlur ? 0.72 : 0.80),
                    ],
            )
          : null,
      borderRadius: BorderRadius.circular(borderRadius),
      border: glassBorder,
      boxShadow: [
        BoxShadow(
          color: (isDark ? Colors.black : const Color(0xFF0F172A))
              .withValues(alpha: isDark ? 0.30 : 0.06),
          blurRadius: isDark ? 20 : 18,
          spreadRadius: -3,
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

    if (enableBlur) {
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
