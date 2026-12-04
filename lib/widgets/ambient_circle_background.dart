import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class AmbientCircleBackground extends StatefulWidget {
  final Widget child;

  const AmbientCircleBackground({super.key, required this.child});

  @override
  State<AmbientCircleBackground> createState() =>
      _AmbientCircleBackgroundState();
}

class _AmbientCircleBackgroundState extends State<AmbientCircleBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _seconds = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    // Monotonic elapsed-time ticker avoids loop seam jumps and renders smoothly
    // at native display refresh rates (60/90/120Hz) without widget rebuilds.
    _ticker = createTicker((elapsed) {
      _seconds.value = elapsed.inMicroseconds / 1000000.0;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Static base atmospheric gradient (isolated in its own RepaintBoundary)
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              isComplex: true,
              willChange: false,
              painter: _StaticAtmospherePainter(isDark: isDark),
            ),
          ),
        ),

        // Smooth 90/120fps animated orbs, halo rings, and rising glass bubbles
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              isComplex: true,
              willChange: true,
              painter: _FluidAmbientPainter(
                secondsListenable: _seconds,
                isDark: isDark,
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

class _StaticAtmospherePainter extends CustomPainter {
  final bool isDark;

  const _StaticAtmospherePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                Color(0xFF050814),
                Color(0xFF0B1224),
                Color(0xFF071522),
              ]
            : const [
                Color(0xFFE7EFFA),
                Color(0xFFF1F5FB),
                Color(0xFFE2F2FA),
              ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Corner atmospheric washes
    final r1Center = Offset(size.width * 0.14, size.height * 0.14);
    canvas.drawCircle(
      r1Center,
      size.width * 0.56,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF0284C7).withValues(alpha: isDark ? 0.18 : 0.22),
            Colors.transparent,
          ],
        ).createShader(
            Rect.fromCircle(center: r1Center, radius: size.width * 0.56)),
    );

    final r2Center = Offset(size.width * 0.88, size.height * 0.22);
    canvas.drawCircle(
      r2Center,
      size.width * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF0D9488).withValues(alpha: isDark ? 0.14 : 0.20),
            Colors.transparent,
          ],
        ).createShader(
            Rect.fromCircle(center: r2Center, radius: size.width * 0.52)),
    );
  }

  @override
  bool shouldRepaint(_StaticAtmospherePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _FluidAmbientPainter extends CustomPainter {
  final ValueNotifier<double> secondsListenable;
  final bool isDark;

  _FluidAmbientPainter({
    required this.secondsListenable,
    required this.isDark,
  }) : super(repaint: secondsListenable);

  // [leftRatio, size, speedCyclesPerSec, initialPhase, driftPx]
  static const _bubbles = [
    [0.06, 16.0, 0.042, 0.10, 22.0],
    [0.14, 38.0, 0.028, 0.45, -26.0],
    [0.23, 14.0, 0.048, 0.25, 18.0],
    [0.32, 50.0, 0.024, 0.70, -30.0],
    [0.42, 22.0, 0.036, 0.35, 22.0],
    [0.52, 56.0, 0.022, 0.80, -34.0],
    [0.62, 18.0, 0.044, 0.40, 20.0],
    [0.72, 42.0, 0.030, 0.60, -24.0],
    [0.82, 16.0, 0.046, 0.20, 22.0],
    [0.91, 46.0, 0.026, 0.85, -26.0],
    [0.19, 28.0, 0.032, 0.90, -20.0],
    [0.67, 26.0, 0.034, 0.05, 18.0],
  ];

  final Paint _orbPaint = Paint();
  final Paint _haloPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _bubbleFillPaint = Paint();
  final Paint _bubbleRingPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _glintPaint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final s = secondsListenable.value;
    // Slow, serene angular frequencies (~22-36s per full cycle, never resets)
    final t1 = s * 0.24;
    final t2 = s * 0.19;
    final t3 = s * 0.29;

    // 1. Drifting Liquid Orbs (Cohesive Ocean Cyan / Teal / Indigo / Warm Amber)
    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.08 + math.sin(t1) * 34,
        size.height * 0.06 + math.cos(t2) * 28,
      ),
      radius: 185 + math.sin(t3 * 0.8) * 16,
      c1: isDark
          ? const Color(0xFF0EA5E9).withValues(alpha: 0.24)
          : const Color(0xFF38BDF8).withValues(alpha: 0.42),
      c2: isDark
          ? const Color(0xFF0284C7).withValues(alpha: 0.09)
          : const Color(0xFF7DD3FC).withValues(alpha: 0.18),
    );

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.94 - math.cos(t2 * 0.9) * 32,
        size.height * 0.20 + math.sin(t1 * 1.1) * 26,
      ),
      radius: 165 + math.cos(t2) * 14,
      c1: isDark
          ? const Color(0xFF4F46E5).withValues(alpha: 0.24)
          : const Color(0xFF6366F1).withValues(alpha: 0.34),
      c2: isDark
          ? const Color(0xFF4338CA).withValues(alpha: 0.08)
          : const Color(0xFFA5B4FC).withValues(alpha: 0.15),
    );

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.28 + math.sin(t2 + 1.4) * 30,
        size.height * 0.96 - math.cos(t1 * 0.85) * 26,
      ),
      radius: 170 + math.sin(t1) * 15,
      c1: isDark
          ? const Color(0xFF14B8A6).withValues(alpha: 0.22)
          : const Color(0xFF2DD4BF).withValues(alpha: 0.38),
      c2: isDark
          ? const Color(0xFF0D9488).withValues(alpha: 0.08)
          : const Color(0xFF99F6E4).withValues(alpha: 0.16),
    );

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.84 + math.cos(t3 * 0.75) * 24,
        size.height * 0.80 + math.sin(t2 * 1.05) * 24,
      ),
      radius: 125 + math.sin(t3 * 0.9) * 12,
      c1: isDark
          ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
          : const Color(0xFFFBBF24).withValues(alpha: 0.34),
      c2: isDark
          ? const Color(0xFFD97706).withValues(alpha: 0.05)
          : const Color(0xFFFDE68A).withValues(alpha: 0.14),
    );

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.52 + math.cos(t1 * 0.7 + 2.1) * 26,
        size.height * 0.48 + math.sin(t3 * 0.7) * 22,
      ),
      radius: 105 + math.cos(t2 * 1.1) * 10,
      c1: isDark
          ? const Color(0xFF38BDF8).withValues(alpha: 0.12)
          : const Color(0xFF60A5FA).withValues(alpha: 0.24),
      c2: Colors.transparent,
    );

    // 2. Smooth Breathing Halo Rings
    final pulse1 = 1.0 + math.sin(t1 * 1.2) * 0.06;
    _haloPaint
      ..strokeWidth = isDark ? 1.2 : 1.8
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.11 + math.sin(t1 * 1.2) * 0.04)
          : const Color(0xFF0284C7)
              .withValues(alpha: 0.22 + math.sin(t1 * 1.2) * 0.06);
    canvas.drawCircle(
      Offset(size.width + 36, -36),
      188 * pulse1,
      _haloPaint,
    );

    final pulse2 = 1.0 + math.cos(t2 * 1.2) * 0.06;
    _haloPaint
      ..strokeWidth = isDark ? 1.2 : 1.8
      ..color = isDark
          ? const Color(0xFF38BDF8)
              .withValues(alpha: 0.11 + math.cos(t2 * 1.2) * 0.04)
          : const Color(0xFF0D9488)
              .withValues(alpha: 0.20 + math.cos(t2 * 1.2) * 0.06);
    canvas.drawCircle(
      Offset(-28, size.height + 28),
      152 * pulse2,
      _haloPaint,
    );

    // 3. Silky Rising Translucent Glass Bubbles (no MaskFilter.blur overhead)
    for (final b in _bubbles) {
      final leftRatio = b[0];
      final bSize = b[1];
      final speed = b[2];
      final phase = b[3];
      final driftPx = b[4];

      final cycle = (s * speed + phase) % 1.0;
      final y = size.height + bSize - cycle * (size.height + bSize * 2.2);
      final drift = math.sin(cycle * math.pi * 2) * driftPx;
      final x = size.width * leftRatio + drift;

      // Smooth cosine ease-in/out envelope
      double opacity;
      if (cycle < 0.12) {
        opacity = Curves.easeOut.transform(cycle / 0.12);
      } else if (cycle > 0.84) {
        opacity = Curves.easeIn.transform((1.0 - cycle) / 0.16);
      } else {
        opacity = 1.0;
      }

      final center = Offset(x, y);
      final radius = bSize / 2;
      final bubbleRect = Rect.fromCenter(center: center, width: bSize, height: bSize);

      if (isDark) {
        final a = (opacity * 0.30).clamp(0.0, 1.0);
        _bubbleFillPaint.shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white.withValues(alpha: a * 0.85),
            const Color(0xFF38BDF8).withValues(alpha: a * 0.20),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(bubbleRect);
        canvas.drawCircle(center, radius, _bubbleFillPaint);

        _bubbleRingPaint
          ..strokeWidth = 0.9
          ..color = Colors.white.withValues(alpha: a * 0.55);
        canvas.drawCircle(center, radius, _bubbleRingPaint);
      } else {
        final a = (opacity * 0.65).clamp(0.0, 1.0);
        _bubbleFillPaint.shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white.withValues(alpha: a * 0.95),
            const Color(0xFFBAE6FD).withValues(alpha: a * 0.42),
            const Color(0xFFE0F2FE).withValues(alpha: a * 0.12),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(bubbleRect);
        canvas.drawCircle(center, radius, _bubbleFillPaint);

        _bubbleRingPaint
          ..strokeWidth = 1.2
          ..color = const Color(0xFF0284C7).withValues(alpha: a * 0.38);
        canvas.drawCircle(center, radius, _bubbleRingPaint);

        _glintPaint.color = Colors.white.withValues(alpha: a * 0.92);
        canvas.drawCircle(
          Offset(x - radius * 0.34, y - radius * 0.34),
          (radius * 0.25).clamp(1.4, 4.5),
          _glintPaint,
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
    _orbPaint.shader = RadialGradient(
      colors: [c1, c2, Colors.transparent],
      stops: const [0.0, 0.58, 1.0],
    ).createShader(rect);
    canvas.drawCircle(center, radius, _orbPaint);
  }

  @override
  bool shouldRepaint(_FluidAmbientPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.secondsListenable != secondsListenable;
}
