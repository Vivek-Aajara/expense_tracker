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

/// Floating iOS Dynamic Glass bottom navigation dock with spring liquid glass cylinder expansion physics,
/// active glowing capsule pill indicators, haptic feedback, and Day/Night adaptive contrast.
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

    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottomInset > 0 ? bottomInset + 4 : 12),
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0C1327).withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.16)
                      : Colors.white.withValues(alpha: 0.95),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : const Color(0xFF0F172A))
                        .withValues(alpha: isDark ? 0.50 : 0.14),
                    blurRadius: 28,
                    spreadRadius: -2,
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
                          scaleDown: 0.88,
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
                                    ? const [Color(0xFF0284C7), Color(0xFF0D9488)]
                                    : const [Color(0xFF0F172A), Color(0xFF0284C7)],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isDark
                                          ? const Color(0xFF0284C7)
                                          : const Color(0xFF0F172A))
                                      .withValues(alpha: 0.45),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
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
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutBack,
                          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                          padding: EdgeInsets.symmetric(
                            horizontal: selected ? 10 : 6,
                            vertical: selected ? 8 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? (isDark
                                    ? accent.withValues(alpha: 0.22)
                                    : accent.withValues(alpha: 0.12))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: selected
                                  ? (isDark
                                      ? accent.withValues(alpha: 0.45)
                                      : accent.withValues(alpha: 0.28))
                                  : Colors.transparent,
                              width: 1.2,
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: accent.withValues(alpha: isDark ? 0.25 : 0.12),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: selected ? 1.18 : 1.0,
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutBack,
                                child: Icon(
                                  selected ? tab.activeIcon : tab.icon,
                                  size: 20,
                                  color: selected ? activeColor : inactiveColor,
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
                                    color: selected ? activeColor : inactiveColor,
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
