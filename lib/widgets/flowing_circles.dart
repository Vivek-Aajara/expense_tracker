import 'dart:math' as math;

import 'package:expense_tracker/core/theme/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

/// Only the decoration repaints while the financial data remains still.
class FlowingCircles extends StatefulWidget {
  const FlowingCircles({super.key, this.engraving = false});
  final bool engraving;
  @override
  State<FlowingCircles> createState() => _FlowingCirclesState();
}

class _FlowingCirclesState extends State<FlowingCircles>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 36));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = Provider.of<ThemeProvider>(context).circles &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (enabled && !clock.isAnimating) {
      clock.repeat();
    } else if (!enabled && clock.isAnimating) {
      clock.stop();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: RepaintBoundary(
          child: CustomPaint(
              painter: _Circles(
                  clock, Theme.of(context).colorScheme, widget.engraving))));
}

class _Circles extends CustomPainter {
  _Circles(this.clock, this.colors, this.engraving) : super(repaint: clock);
  final Animation<double> clock;
  final ColorScheme colors;
  final bool engraving;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = clock.value * math.pi * 2;
    final w = size.width, h = size.height;
    canvas.clipRect(Offset.zero & size);
    if (engraving) {
      // Nested ellipses, like the fine linework on a banknote.
      final pen = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85;
      canvas.translate(w * .93, h * .18);
      final radius = math.min(w * .36, h * .94);
      for (var i = 0; i < 34; i++) {
        final t = i / 33;
        canvas.save();
        canvas.rotate(-.78 + .99 * t + .13 * math.sin(phase + t * 2));
        pen.color = colors.tertiaryContainer.withValues(alpha: .12 + .29 * t);
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(t * radius * .28, 0),
                width: radius * 2,
                height: radius * (.68 + .59 * t)),
            pen);
        canvas.restore();
      }
      return;
    }
    final radius = math.min(size.shortestSide * .58, 390.0);
    for (var i = 0; i < 3; i++) {
      final a = phase + i * math.pi * 2 / 3;
      final center = Offset(
          w * (i == 1 ? 0.02 : .96) + radius * .29 * math.cos(a),
          h * (.07 + .4 * i) + radius * .34 * math.sin(a));
      final r = radius * (.91 + .09 * math.cos(a));
      final color = i == 1 ? colors.tertiaryContainer : colors.primary;
      final wash = Paint()
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: i == 1 ? 0.19 : .095),
          color.withValues(alpha: 0)
        ]).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, wash);
      final pen = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = colors.primary.withValues(alpha: .058);
      canvas.drawCircle(center, r * .79, pen);
      canvas.drawCircle(
          center + Offset(12 * math.sin(a), 18 * math.cos(a)), r * .92, pen);
    }
  }

  @override
  bool shouldRepaint(_Circles old) =>
      old.colors != colors || old.engraving != engraving || old.clock != clock;
}
