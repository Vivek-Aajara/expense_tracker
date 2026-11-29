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
      // A continuous loop keeps the orbs gliding forward. Reversing a
      // controller makes the movement visibly pause and travel backwards at
      // either end of the cycle.
      duration: const Duration(seconds: 18),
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
        // Same layered indigo, pink, sky and amber atmosphere as the React dashboard.
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [
                        Color(0xFF060814),
                        Color(0xFF0E1026),
                        Color(0xFF071625)
                      ]
                    : const [
                        Color(0xFFEEF2FF),
                        Color(0xFFF8F5FF),
                        Color(0xFFE6F6FF)
                      ],
              ),
            ),
          ),
        ),

        // Animated Ambient Circles of Multiple Sizes & Vibrant Colors
        IgnorePointer(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value * math.pi * 2;
                // Each layer has its own phase and travel distance, instead
                // of all circles moving on the same line.
                final float1 = math.sin(t) * 22;
                final float2 = math.cos(t * .82) * 28;
                final scale1 = 1.0 + math.sin(t * 1.15) * .12;
                final scale2 = 1.0 + math.cos(t * .9 + 1.3) * .10;

                return Stack(
                  children: [
                    // Large drifting liquid-color orbs.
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
                                const Color(0xFFEC4899)
                                    .withOpacity(isDark ? 0.26 : 0.32),
                                const Color(0xFFF472B6)
                                    .withOpacity(isDark ? 0.14 : 0.20),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Indigo orb at the upper-left.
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
                                const Color(0xFF4F46E5)
                                    .withOpacity(isDark ? 0.30 : 0.34),
                                const Color(0xFF818CF8)
                                    .withOpacity(isDark ? 0.17 : 0.20),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Sky and amber lower glows.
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
                                const Color(0xFF38BDF8)
                                    .withOpacity(isDark ? 0.14 : 0.18),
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
          ),
        ),

        // Foreground Content
        Positioned.fill(child: widget.child),
      ],
    );
  }
}
