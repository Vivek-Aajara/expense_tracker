import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';

class PaisoNavTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isAddButton;

  const PaisoNavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.isAddButton = false,
  });
}

class PaisoBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAddTap;
  final List<PaisoNavTab> tabs;

  const PaisoBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.outlineVariant))),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (int i = 0; i < tabs.length; i++)
                Expanded(child: _destination(context, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _destination(BuildContext context, int index) {
    final tab = tabs[index];
    final selected = index == currentIndex;
    final colors = Theme.of(context).colorScheme;
    final ink = selected ? colors.primary : colors.onSurfaceVariant;
    if (tab.isAddButton) {
      return Center(
        heightFactor: 1,
        child: IconButton.filled(
          tooltip: 'Add transaction',
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: const CircleBorder(),
          ),
          icon: Icon(tab.icon, size: 28),
          onPressed: onAddTap,
        ),
      );
    }
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(index);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(3, 8, 3, 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                    color: selected
                        ? colors.secondaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20)),
                child: Icon(selected ? tab.activeIcon : tab.icon,
                    color: ink, size: 21)),
            const SizedBox(height: 5),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tab.label,
                    style: TextStyle(
                        color: ink,
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500))),
          ]),
        ),
      ),
    );
  }
}
