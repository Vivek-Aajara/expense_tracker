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

/// Floating frosted glass bottom navigation dock with a central elevated Add Transaction button,
/// active capsule pill indicators, haptic feedback, and Day/Night adaptive contrast.
class PaisioBottomNavBar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset > 0 ? bottomInset + 4 : 10),
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          const Color(0xFF131B31).withOpacity(0.88),
                          const Color(0xFF0A0F1F).withOpacity(0.92),
                        ]
                      : [
                          Colors.white.withOpacity(0.92),
                          const Color(0xFFF3F7FD).withOpacity(0.86),
                        ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.14)
                      : Colors.white.withOpacity(0.95),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : const Color(0xFF0F172A))
                        .withOpacity(isDark ? 0.45 : 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(tabs.length, (i) {
                  final tab = tabs[i];

                  if (tab.isAddButton) {
                    return Expanded(
                      child: Center(
                        child: BouncyTap(
                          enableHaptic: true,
                          scaleDown: 0.90,
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            onAddTap();
                          },
                          child: Container(
                            height: 52,
                            width: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isDark
                                    ? [
                                        const Color(0xFF0284C7),
                                        const Color(0xFF0D9488),
                                      ]
                                    : [
                                        const Color(0xFF0F172A),
                                        const Color(0xFF0284C7),
                                      ],
                              ),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.35),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isDark
                                          ? const Color(0xFF0284C7)
                                          : const Color(0xFF0F172A))
                                      .withOpacity(0.45),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              size: 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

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
                              horizontal: 2, vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 6),
                          decoration: BoxDecoration(
                            color: selected
                                ? (isDark
                                    ? accent.withOpacity(0.16)
                                    : AppColors.ink.withOpacity(0.08))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? (isDark
                                      ? accent.withOpacity(0.28)
                                      : AppColors.ink.withOpacity(0.14))
                                  : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: selected ? 1.12 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutBack,
                                child: Icon(
                                  selected ? tab.activeIcon : tab.icon,
                                  size: 21,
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
                                    color:
                                        selected ? activeColor : inactiveColor,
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
    );
  }
}
