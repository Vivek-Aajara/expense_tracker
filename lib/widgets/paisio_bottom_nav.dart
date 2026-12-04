import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';

class PaisioNavTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const PaisioNavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Floating frosted glass bottom navigation dock with sliding UI indicator bars,
/// active capsule pill, haptic feedback, and Day/Night adaptive contrast.
class PaisioBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PaisioNavTab> tabs;

  const PaisioBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottomInset > 0 ? bottomInset + 6 : 12),
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          const Color(0xFF131B31).withValues(alpha: 0.86),
                          const Color(0xFF0A0F1F).withValues(alpha: 0.90),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.88),
                          const Color(0xFFF3F7FD).withValues(alpha: 0.84),
                        ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.13)
                      : Colors.white.withValues(alpha: 0.92),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : const Color(0xFF0F172A))
                        .withValues(alpha: isDark ? 0.45 : 0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final tabWidth = constraints.maxWidth / tabs.length;
                  final barWidth = (tabWidth * 0.44).clamp(24.0, 38.0);

                  return Stack(
                    children: [
                      // Animated Top Glowing UI Indicator Bar
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        top: 0,
                        left: currentIndex * tabWidth + (tabWidth - barWidth) / 2,
                        child: Container(
                          width: barWidth,
                          height: 3.2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [AppColors.primaryLight, AppColors.tealLight]
                                  : [AppColors.ink, AppColors.primary],
                            ),
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(6),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.55),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Tab Items Row
                      Row(
                        children: List.generate(tabs.length, (i) {
                          final tab = tabs[i];
                          final selected = i == currentIndex;
                          final activeColor =
                              isDark ? AppColors.primaryLight : AppColors.ink;
                          final inactiveColor = isDark
                              ? const Color(0xFF8B99B8)
                              : const Color(0xFF64748B);

                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (i != currentIndex) {
                                  HapticFeedback.lightImpact();
                                  onTap(i);
                                }
                              },
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 3, vertical: 7),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? (isDark
                                            ? accent.withValues(alpha: 0.14)
                                            : AppColors.ink
                                                .withValues(alpha: 0.08))
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: selected
                                          ? (isDark
                                              ? accent.withValues(alpha: 0.25)
                                              : AppColors.ink
                                                  .withValues(alpha: 0.12))
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedScale(
                                        scale: selected ? 1.10 : 1.0,
                                        duration:
                                            const Duration(milliseconds: 220),
                                        curve: Curves.easeOutBack,
                                        child: Icon(
                                          selected ? tab.activeIcon : tab.icon,
                                          size: 20,
                                          color: selected
                                              ? activeColor
                                              : inactiveColor,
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
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
