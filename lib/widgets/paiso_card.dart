import 'package:expense_tracker/core/theme/material.dart';

/// One opaque surface for sections and sheets, including those over a scrim.
class PaisoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final Border? border;
  final VoidCallback? onTap;

  const PaisoCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.color,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(borderRadius);
    final content =
        Padding(padding: padding ?? const EdgeInsets.all(18), child: child);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        boxShadow: [
          BoxShadow(
              color: colors.shadow.withValues(alpha: .035),
              blurRadius: 16,
              offset: const Offset(0, 5))
        ],
        borderRadius: radius,
        border: border ?? Border.all(color: colors.outlineVariant),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? content
            : InkWell(onTap: onTap, borderRadius: radius, child: content),
      ),
    );
  }
}
