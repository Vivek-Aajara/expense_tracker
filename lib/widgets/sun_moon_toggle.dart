import 'package:expense_tracker/core/theme/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class SunMoonToggle extends StatelessWidget {
  const SunMoonToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => context.read<ThemeProvider>().toggleTheme(brightness),
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}
