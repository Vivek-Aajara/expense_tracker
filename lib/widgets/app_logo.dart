import 'package:expense_tracker/core/theme/material.dart';

class PaisioLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const PaisioLogo({super.key, this.size = 40, this.showText = true});

  @override
  Widget build(BuildContext context) {
    final mark = ClipRRect(
      borderRadius: BorderRadius.circular(size * .25),
      child: Image.asset('assets/branding/paisio-logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          excludeFromSemantics: showText,
          semanticLabel: showText ? null : 'Paisio'),
    );
    if (!showText) return mark;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      mark,
      const SizedBox(width: 10),
      Text('Paisio', style: Theme.of(context).textTheme.titleLarge),
    ]);
  }
}
