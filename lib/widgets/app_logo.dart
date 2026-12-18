import 'package:expense_tracker/core/theme/material.dart';

class PaisoLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const PaisoLogo({super.key, this.size = 40, this.showText = true});

  @override
  Widget build(BuildContext context) {
    final mark = ClipRRect(
      borderRadius: BorderRadius.circular(size * .25),
      child: Image.asset('assets/branding/paiso-logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          excludeFromSemantics: showText,
          semanticLabel: showText ? null : 'Paiso'),
    );
    if (!showText) return mark;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      mark,
      const SizedBox(width: 10),
      Text('Paiso',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.9)),
    ]);
  }
}
