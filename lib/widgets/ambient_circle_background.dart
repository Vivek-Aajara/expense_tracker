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
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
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
        // Base Theme Background Color
        Positioned.fill(
          child: Container(
            color: isDark ? const Color(0xFF0B0F17) : const Color(0xFFF1F5F9),
          ),
        ),

        // Animated Ambient Circles of Multiple Sizes & Vibrant Colors
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final float1 = math.sin(t * math.pi * 2) * 20;
            final float2 = math.cos(t * math.pi * 2) * 25;
            final scale1 = 1.0 + math.sin(t * math.pi) * 0.15;
            final scale2 = 1.0 + math.cos(t * math.pi) * 0.12;

            return Stack(
              children: [
                // Circle 1: Large Top Right Emerald/Cyan Glow (Size 320px)
                Positioned(
                  top: -80 + float1,
                  right: -80 - float2,
                  child: Transform.scale(
                    scale: scale1,
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF10B981)
                                .withOpacity(isDark ? 0.28 : 0.35),
                            const Color(0xFF06B6D4)
                                .withOpacity(isDark ? 0.15 : 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Circle 2: Medium Left Indigo/Violet Glow (Size 240px)
                Positioned(
                  top: 260 - float2,
                  left: -100 + float1,
                  child: Transform.scale(
                    scale: scale2,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF6366F1)
                                .withOpacity(isDark ? 0.25 : 0.3),
                            const Color(0xFFA855F7)
                                .withOpacity(isDark ? 0.12 : 0.18),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Circle 3: Large Bottom Right Amber/Rose Glow (Size 360px)
                Positioned(
                  bottom: -100 + float2,
                  right: -90 + float1,
                  child: Transform.scale(
                    scale: scale1,
                    child: Container(
                      width: 360,
                      height: 360,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFF59E0B)
                                .withOpacity(isDark ? 0.22 : 0.28),
                            const Color(0xFFF43F5E)
                                .withOpacity(isDark ? 0.12 : 0.18),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Circle 4: Small Center Accent Mint Circle (Size 120px)
                Positioned(
                  top: 480 + float1,
                  right: 40 - float2,
                  child: Transform.scale(
                    scale: scale2,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF34D399)
                                .withOpacity(isDark ? 0.25 : 0.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Circle 5: Tiny Floating Top Left Pulse Circle (Size 70px)
                Positioned(
                  top: 80 - float1,
                  left: 30 + float2,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF38BDF8)
                              .withOpacity(isDark ? 0.3 : 0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        // Foreground Content
        Positioned.fill(child: widget.child),
      ],
    );
  }
}
