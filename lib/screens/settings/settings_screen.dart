import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../widgets/app_logo.dart';
import '../../utils/currency_formatter.dart';
import '../categories/category_modal.dart';
import '../../widgets/paiso_card.dart';
import '../../widgets/paiso_color_picker.dart';
import '../budget/budget_modal.dart';
import '../profile/profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _configureApi() async {
    final controller = TextEditingController(text: DioClient.instance.baseUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Connect to Paiso service'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'Use a trusted server. Paiso sends your sign-in token to this address.'),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'API address',
              hintText: 'https://example.com/api/',
            ),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, '__reset__'),
              child: const Text('Use default')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Save & retry')),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    if (result == '__reset__') {
      await DioClient.instance.resetBaseUrl();
    } else if (result.trim().isNotEmpty) {
      await DioClient.instance.setBaseUrl(result);
    } else {
      return;
    }
    if (!mounted) return;
    await context.read<ExpenseProvider>().fetchData();
    if (mounted) setState(() {});
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You’ll need to sign in again on this device.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.rose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expenses = context.watch<ExpenseProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                const AppearanceCard(),
                const SizedBox(height: 20),
                _Group(title: 'Money', children: [
                  ListTile(
                    leading: const Icon(Icons.track_changes_outlined),
                    title: const Text('Monthly budget'),
                    subtitle: Text(expenses.monthlyBudget > 0
                        ? formatINR(expenses.monthlyBudget)
                        : 'Set a limit'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => BudgetModal.show(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Categories'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => CategoryModal.show(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.ios_share_rounded),
                    title: const Text('Export CSV'),
                    subtitle: Text(expenses.expenses.isEmpty
                        ? 'No entries to export'
                        : 'Share the current list'),
                    enabled: expenses.expenses.isNotEmpty,
                    onTap: () => CsvExporter.exportAndShareExpenses(
                      viewSize: MediaQuery.sizeOf(context),
                      expenses: expenses.expenses,
                      month: expenses.selectedMonth,
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                _Group(title: 'Account', children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Profile'),
                    subtitle: user == null ? null : Text(user.username),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen())),
                  ),
                  ListTile(
                    leading: const Icon(Icons.dns_outlined),
                    title: const Text('Server address'),
                    subtitle: Text(DioClient.instance.baseUrl,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _configureApi,
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Sign out'),
                    textColor: theme.colorScheme.error,
                    iconColor: theme.colorScheme.error,
                    onTap: () => _confirmLogout(context),
                  ),
                ]),
                const SizedBox(height: 28),
                const Center(child: PaisoLogo(size: 30, showText: false)),
                const SizedBox(height: 8),
                Text('Paiso · Made by Vivek Aajara',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          PaisoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                  children:
                      ListTile.divideTiles(context: context, tiles: children)
                          .toList())),
        ],
      );
}

class AppearanceCard extends StatelessWidget {
  const AppearanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ThemeProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final key = settings.accentKey;
    final seed = AppTheme.seedFor(key, settings.customColor);

    Future<void> chooseCustom() async {
      final picked = await PaisoColorPickerSheet.show(context, seed);
      if (picked != null && context.mounted) {
        await settings.setCustomColor(picked);
      }
    }

    return PaisoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Appearance', style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final mode in [
              ThemeMode.system,
              ThemeMode.light,
              ThemeMode.dark
            ])
              Expanded(
                  child: _ModePreview(
                      mode: mode,
                      seed: seed,
                      selected: settings.themeMode == mode)),
          ],
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: Text('Colour palette', style: theme.textTheme.titleSmall)),
          TextButton.icon(
            icon: const Icon(Icons.colorize_outlined, size: 16),
            label: const Text('Custom'),
            onPressed: chooseCustom,
          ),
        ]),
        LayoutBuilder(builder: (_, box) {
          final columns = box.maxWidth >= 560 ? 3 : 2;
          final width = (box.maxWidth - (columns - 1) * 8) / columns;
          return Wrap(spacing: 8, runSpacing: 8, children: [
            for (final entry in AppTheme.collection.entries)
              _Swatch(
                  width: width,
                  name: entry.value.name,
                  base: entry.value.base,
                  trim: entry.value.trim,
                  selected: entry.key == key,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setAccentKey(entry.key);
                  }),
            if (key == 'custom')
              _Swatch(
                  width: width,
                  name: 'Custom colour',
                  base: seed,
                  trim: colors.tertiaryContainer,
                  selected: true,
                  onTap: chooseCustom),
          ]);
        }),
        const SizedBox(height: 14),
        const Divider(height: 1),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Flowing circles'),
          subtitle: Text(MediaQuery.disableAnimationsOf(context)
              ? 'Paused by device settings'
              : 'Gentle movement on Home'),
          value: settings.circles,
          onChanged: settings.setCircles,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Use device font'),
          subtitle: Text(settings.useSystemFont ? 'System default' : 'Manrope'),
          value: settings.useSystemFont,
          onChanged: settings.setUseSystemFont,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Instant theme changes'),
          value: settings.isLowEndMode,
          onChanged: settings.setLowEndMode,
        ),
      ]),
    );
  }
}

class _ModePreview extends StatelessWidget {
  final ThemeMode mode;
  final Color seed;
  final bool selected;
  const _ModePreview(
      {required this.mode, required this.seed, required this.selected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final light = AppTheme.palette(Brightness.light, seed);
    final dark = AppTheme.palette(Brightness.dark, seed);
    final label = switch (mode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };

    Widget sample(ColorScheme palette) => Expanded(
            child: ColoredBox(
          color: palette.surfaceContainerLowest,
          child: Padding(
              padding: const EdgeInsets.all(7),
              child: Column(children: [
                Container(
                    height: 20,
                    decoration: BoxDecoration(
                        color: palette.primary,
                        borderRadius: BorderRadius.circular(5))),
                const SizedBox(height: 6),
                Container(
                    height: 12,
                    decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(4))),
              ])),
        ));

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.selectionClick();
          context.read<ThemeProvider>().setThemeMode(mode);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(children: [
            Container(
              clipBehavior: Clip.antiAlias,
              foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: selected ? colors.primary : colors.outlineVariant,
                      width: selected ? 2 : 1)),
              decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                if (mode != ThemeMode.dark) sample(light),
                if (mode != ThemeMode.light) sample(dark),
              ]),
            ),
            const SizedBox(height: 7),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant))),
          ]),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(
      {required this.width,
      required this.name,
      required this.base,
      required this.trim,
      required this.selected,
      required this.onTap});
  final double width;
  final String name;
  final Color base, trim;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
        width: width,
        child: Tooltip(
            message: name,
            excludeFromSemantics: true,
            child: Semantics(
                selected: selected,
                button: true,
                child: Material(
                  color: selected ? scheme.secondaryContainer : scheme.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                          color:
                              selected ? scheme.primary : scheme.outlineVariant,
                          width: selected ? 1.6 : 1)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                      onTap: onTap,
                      child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  ClipRRect(
                                      borderRadius: BorderRadius.circular(7),
                                      child: Row(children: [
                                        ColoredBox(
                                            color: base,
                                            child: const SizedBox(
                                                width: 26, height: 20)),
                                        ColoredBox(
                                            color: trim,
                                            child: const SizedBox(
                                                width: 16, height: 20)),
                                      ])),
                                  const Spacer(),
                                  if (selected)
                                    Icon(Icons.check_circle_rounded,
                                        size: 17, color: scheme.primary),
                                ]),
                                const SizedBox(height: 6),
                                FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w600))),
                              ]))),
                ))));
  }
}
