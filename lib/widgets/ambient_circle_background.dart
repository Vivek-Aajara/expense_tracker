import 'dart:math' as math;
import 'package:flutter/material.dart';

class AmbientCircleBackground extends StatefulWidget {
  final Widget child;

  const AmbientCircleBackground({super.key, required this.child});

  @override
  State<AmbientCircleBackground> createState() =>
      _AmbientCircleBackgroundState();
}

class _AmbientCircleBackgroundState extends State<AmbientCircleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Base canvas filling entire background
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _ExpenseDashboardCanvasPainter(
                  progress: _controller.value,
                  isDark: isDark,
                ),
              ),
            ),
          ),
        ),

        // Foreground application content
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

/// Multi-layered background:
/// 1. Radial atmospheric gradients (Page theme)
/// 2. 7 Multi-sized liquid color orbs drifting organically
/// 3. Concentric glass halo rings pulsing gently
/// 4. Translucent iOS-style glass bubbles rising smoothly
class _ExpenseDashboardCanvasPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _ExpenseDashboardCanvasPainter({
    required this.progress,
    required this.isDark,
  });

  // [leftRatio, size, speedRatio, delayPhase, driftPx]
  static const _bubbles = [
    [0.05, 18.0, 1.1, 0.1, 26.0],
    [0.12, 42.0, 0.7, 0.45, -32.0],
    [0.20, 16.0, 1.3, 0.25, 20.0],
    [0.28, 56.0, 0.6, 0.7, -40.0],
    [0.36, 24.0, 0.95, 0.35, 28.0],
    [0.44, 14.0, 1.4, 0.15, -18.0],
    [0.52, 64.0, 0.55, 0.8, -44.0],
    [0.60, 20.0, 1.15, 0.4, 24.0],
    [0.68, 46.0, 0.75, 0.6, -30.0],
    [0.76, 16.0, 1.25, 0.2, 28.0],
    [0.84, 52.0, 0.65, 0.85, -34.0],
    [0.92, 22.0, 1.05, 0.5, 22.0],
    [0.16, 32.0, 0.85, 0.9, -24.0],
    [0.64, 28.0, 0.9, 0.05, 20.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * math.pi * 2;

    // 1. Base Gradient Atmosphere
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                Color(0xFF060814),
                Color(0xFF0E1026),
                Color(0xFF071625),
              ]
            : const [
                Color(0xFFE0E7FF),
                Color(0xFFF3E8FF),
                Color(0xFFE0F2FE),
              ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Radial accents in corners
    final r1Center = Offset(size.width * 0.15, size.height * 0.15);
    final r1Paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF4F46E5).withValues(alpha: isDark ? 0.24 : 0.42),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: r1Center, radius: size.width * 0.55));
    canvas.drawCircle(r1Center, size.width * 0.55, r1Paint);

    final r2Center = Offset(size.width * 0.85, size.height * 0.20);
    final r2Paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFEC4899).withValues(alpha: isDark ? 0.20 : 0.38),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: r2Center, radius: size.width * 0.50));
    canvas.drawCircle(r2Center, size.width * 0.50, r2Paint);

    // 2. Drifting Multi-Colored Liquid Orbs
    // Orb 1: Indigo
    _drawOrb(
      canvas,
      center: Offset(
        -40 + math.sin(t) * 36,
        -20 + math.cos(t * 0.8) * 30,
      ),
      radius: 190 + math.sin(t * 1.1) * 20,
      c1: isDark
          ? const Color(0xFF818CF8).withValues(alpha: 0.36)
          : const Color(0xFF4F46E5).withValues(alpha: 0.68),
      c2: isDark
          ? const Color(0xFF4F46E5).withValues(alpha: 0.16)
          : const Color(0xFF818CF8).withValues(alpha: 0.32),
    );

    // Orb 2: Pink / Magenta
    _drawOrb(
      canvas,
      center: Offset(
        size.width + 30 - math.cos(t * 0.7) * 34,
        size.height * 0.18 + math.sin(t * 0.9) * 28,
      ),
      radius: 160 + math.cos(t * 0.85) * 18,
      c1: isDark
          ? const Color(0xFFF472B6).withValues(alpha: 0.30)
          : const Color(0xFFEC4899).withValues(alpha: 0.62),
      c2: isDark
          ? const Color(0xFFEC4899).withValues(alpha: 0.14)
          : const Color(0xFFF472B6).withValues(alpha: 0.28),
    );

    // Orb 3: Sky Cyan
    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.3 + math.sin(t * 0.95 + 1.2) * 32,
        size.height + 40 - math.cos(t * 0.8) * 30,
      ),
      radius: 170 + math.sin(t * 0.9) * 18,
      c1: isDark
          ? const Color(0xFF38BDF8).withValues(alpha: 0.30)
          : const Color(0xFF0284C7).withValues(alpha: 0.60),
      c2: isDark
          ? const Color(0xFF0284C7).withValues(alpha: 0.12)
          : const Color(0xFF38BDF8).withValues(alpha: 0.28),
    );

    // Orb 4: Warm Amber
    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.85 + math.cos(t * 1.05) * 26,
        size.height * 0.82 + math.sin(t * 0.85) * 24,
      ),
      radius: 120 + math.sin(t * 1.2) * 14,
      c1: isDark
          ? const Color(0xFFFCD34D).withValues(alpha: 0.24)
          : const Color(0xFFF59E0B).withValues(alpha: 0.58),
      c2: isDark
          ? const Color(0xFFF59E0B).withValues(alpha: 0.10)
          : const Color(0xFFFCD34D).withValues(alpha: 0.26),
    );

    // Orb 5: Mint Green
    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.08 + math.sin(t * 1.1 + 0.6) * 22,
        size.height * 0.52 + math.cos(t * 0.9) * 24,
      ),
      radius: 90 + math.cos(t) * 10,
      c1: isDark
          ? const Color(0xFF6EE7B7).withValues(alpha: 0.22)
          : const Color(0xFF10B981).withValues(alpha: 0.54),
      c2: isDark
          ? const Color(0xFF10B981).withValues(alpha: 0.09)
          : const Color(0xFF6EE7B7).withValues(alpha: 0.24),
    );

    // Orb 6: Rose / Coral
    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.56 + math.cos(t * 0.8 + 2.0) * 22,
        size.height * 0.44 + math.sin(t * 1.0) * 20,
      ),
      radius: 75 + math.sin(t * 1.15) * 8,
      c1: isDark
          ? const Color(0xFFFDA4AF).withValues(alpha: 0.20)
          : const Color(0xFFF43F5E).withValues(alpha: 0.50),
      c2: isDark
          ? const Color(0xFFF43F5E).withValues(alpha: 0.08)
          : const Color(0xFFFDA4AF).withValues(alpha: 0.22),
    );

    // 3. Concentric Glass Halo Rings (Pulsing)
    final pulseScale1 = 1.0 + math.sin(t * 0.8) * 0.08;
    final haloPaint1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDark ? 1.5 : 2.2
      ..color = isDark
          ? Colors.white.withValues(
              alpha: (0.16 + math.sin(t * 0.8) * 0.08).clamp(0.08, 0.3))
          : const Color(0xFF4F46E5).withValues(
              alpha: (0.42 + math.sin(t * 0.8) * 0.12).clamp(0.24, 0.58));
    canvas.drawCircle(
      Offset(size.width + 40, -40),
      190 * pulseScale1,
      haloPaint1,
    );

    final pulseScale2 = 1.0 + math.cos(t * 0.8) * 0.08;
    final haloPaint2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDark ? 1.5 : 2.2
      ..color = isDark
          ? Colors.white.withValues(
              alpha: (0.14 + math.cos(t * 0.8) * 0.07).clamp(0.06, 0.26))
          : const Color(0xFFEC4899).withValues(
              alpha: (0.38 + math.cos(t * 0.8) * 0.10).clamp(0.20, 0.54));
    canvas.drawCircle(
      Offset(-30, size.height + 30),
      150 * pulseScale2,
      haloPaint2,
    );

    // 4. Rising Translucent Glass Bubbles
    for (final b in _bubbles) {
      final leftRatio = b[0];
      final bSize = b[1];
      final speed = b[2];
      final delay = b[3];
      final driftPx = b[4];

      final cycle = (progress * speed + delay) % 1.0;
      final y = size.height - cycle * (size.height + bSize * 2);
      final drift = math.sin(cycle * math.pi * 2) * driftPx;
      final x = size.width * leftRatio + drift;

      // Opacity fades in at bottom and out at top
      double opacity;
      if (cycle < 0.1) {
        opacity = cycle / 0.1;
      } else if (cycle > 0.85) {
        opacity = (1.0 - cycle) / 0.15;
      } else {
        opacity = 1.0;
      }

      if (isDark) {
        // NIGHT MODE: EXACT SAME CODE & VISUALS AS BEFORE
        opacity = (opacity * 0.35).clamp(0.0, 1.0);

        final bubbleRect = Rect.fromCenter(
          center: Offset(x, y),
          width: bSize,
          height: bSize,
        );

        final bubbleFill = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: [
              Colors.white.withValues(alpha: opacity * 0.9),
              Colors.white.withValues(alpha: opacity * 0.18),
              Colors.white.withValues(alpha: 0.02),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(bubbleRect);
        canvas.drawCircle(Offset(x, y), bSize / 2, bubbleFill);

        final bubbleRing = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = Colors.white.withValues(alpha: opacity * 0.7);
        canvas.drawCircle(Offset(x, y), bSize / 2, bubbleRing);
      } else {
        // DAY MODE: ENHANCED CONTRAST, PRISMATIC SHEEN & CRISP EDGES
        opacity = (opacity * 0.75).clamp(0.0, 1.0);

        final center = Offset(x, y);
        final radius = bSize / 2;

        // Subtle ambient glass drop-shadow so the bubble lifts from light background
        canvas.drawCircle(
          Offset(x, y + 2.5),
          radius,
          Paint()
            ..color = const Color(0xFF4F46E5).withValues(alpha: opacity * 0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
        );

        // Pearlescent glass fill (translucent white highlight with soft lavender/cyan depth)
        final bubbleRect = Rect.fromCenter(
          center: center,
          width: bSize,
          height: bSize,
        );
        final bubbleFill = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: [
              Colors.white.withValues(alpha: opacity * 0.95),
              const Color(0xFFC7D2FE).withValues(alpha: opacity * 0.40),
              const Color(0xFFE0E7FF).withValues(alpha: opacity * 0.15),
            ],
            stops: const [0.0, 0.50, 1.0],
          ).createShader(bubbleRect);
        canvas.drawCircle(center, radius, bubbleFill);

        // Specular reflection ring (crisp violet/indigo glass edge)
        final bubbleRing = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xFF6366F1).withValues(alpha: opacity * 0.55);
        canvas.drawCircle(center, radius, bubbleRing);

        // Tiny glossy glint on the upper-left of each bubble
        canvas.drawCircle(
          Offset(x - radius * 0.35, y - radius * 0.35),
          (radius * 0.28).clamp(1.5, 5.0),
          Paint()..color = Colors.white.withValues(alpha: opacity * 0.95),
        );
      }
    }
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color c1,
    required Color c2,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [c1, c2, Colors.transparent],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_ExpenseDashboardCanvasPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
