import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/paisio_color_picker.dart';
import '../auth/auth_screen.dart';
import '../budget/budget_modal.dart';
import '../profile/profile_screen.dart';

class DayNightThemeSelectorCard extends StatelessWidget {
  const DayNightThemeSelectorCard({super.key});

  Future<void> _showCustomColorDialog(
      BuildContext context, ThemeProvider themeProvider) async {
    final selected = await PaisioColorPickerSheet.show(
      context,
      themeProvider.customColor,
    );
    if (selected != null) {
      await themeProvider.setCustomColor(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    final themeProvider = context.watch<ThemeProvider>();

    final presets = [
      ('cyan', 'Cyan', const Color(0xFF0284C7)),
      ('indigo', 'Indigo', const Color(0xFF4F46E5)),
      ('emerald', 'Emerald', const Color(0xFF059669)),
      ('amber', 'Amber', const Color(0xFFD97706)),
      ('rose', 'Rose', const Color(0xFFE11D48)),
      ('violet', 'Violet', const Color(0xFF7C3AED)),
      ('teal', 'Teal', const Color(0xFF0D9488)),
      ('lime', 'Lime', const Color(0xFF65A30D)),
      ('pink', 'Pink', const Color(0xFFDB2777)),
      ('orange', 'Orange', const Color(0xFFEA580C)),
    ];

    return GlassCard(
      borderRadius: 24,
      enableBlur: true,
      blurSigma: 18,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.palette_rounded, size: 18, color: accent),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UI & Theme Customization',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Personalize theme colors & device typography',
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 1. Theme Mode Switcher (System, Light, Dark)
          Text(
            'THEME MODE',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : Colors.black.withValues(alpha: 0.08),
              ),
            ),
            child: Row(
              children: [
                _ThemePill(
                  label: 'System (Auto)',
                  icon: Icons.phone_android_rounded,
                  selected: themeProvider.themeMode == ThemeMode.system,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    themeProvider.setThemeMode(ThemeMode.system);
                  },
                ),
                _ThemePill(
                  label: 'Frosted Day',
                  icon: Icons.wb_sunny_rounded,
                  selected: themeProvider.themeMode == ThemeMode.light,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    themeProvider.setThemeMode(ThemeMode.light);
                  },
                ),
                _ThemePill(
                  label: 'Obsidian Night',
                  icon: Icons.nightlight_round,
                  selected: themeProvider.themeMode == ThemeMode.dark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    themeProvider.setThemeMode(ThemeMode.dark);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Font Selector (Phone System Font vs GoogleFonts Manrope)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PHONE SYSTEM FONT',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      themeProvider.useSystemFont
                          ? 'Using native device system font'
                          : 'Using GoogleFonts Fintech typography',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: themeProvider.useSystemFont,
                activeColor: accent,
                onChanged: (val) {
                  HapticFeedback.lightImpact();
                  themeProvider.setUseSystemFont(val);
                },
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 3. Accent Palette Selection Swatches (10 Presets + Custom Hex Creator)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ACCENT COLOR PALETTE',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              InkWell(
                onTap: () => _showCustomColorDialog(context, themeProvider),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.color_lens_rounded, size: 12, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        'Custom Hex',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: presets.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (ctx, idx) {
                if (idx < presets.length) {
                  final acc = presets[idx];
                  final isSelected = themeProvider.accentKey == acc.$1;

                  return BouncyTap(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      themeProvider.setAccentKey(acc.$1);
                    },
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: acc.$3,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: acc.$3.withValues(
                                    alpha: isSelected ? 0.50 : 0.20),
                                blurRadius: isSelected ? 10 : 4,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: isSelected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 18)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          acc.$2,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? accent
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Custom Color Badge Button
                  final isSelected = themeProvider.accentKey == 'custom';
                  final customC = themeProvider.customColor;

                  return BouncyTap(
                    onTap: () => _showCustomColorDialog(context, themeProvider),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: customC,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: customC.withValues(
                                    alpha: isSelected ? 0.50 : 0.20),
                                blurRadius: isSelected ? 10 : 4,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: isSelected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 18)
                              : const Icon(Icons.add_rounded,
                                  color: Colors.white, size: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Custom',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? accent
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? accent.withValues(alpha: 0.22) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.55)
                  : Colors.transparent,
            ),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? accent : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? accent : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        title: const Text('Connect to Paisio service'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'On a real phone, enter your computer’s Wi-Fi address or hosted API URL.'),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'API address',
              hintText: '192.168.1.20:8000/api',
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
        title: const Text('Sign out of Paisio?'),
        content:
            const Text('Are you sure you want to end your current session?'),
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
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    final themeProvider = context.watch<ThemeProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Settings & Workspace',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 124),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeader(title: 'Appearance & Visuals', icon: Icons.tune_rounded),
              const SizedBox(height: 10),

              const DayNightThemeSelectorCard(),
              const SizedBox(height: 22),

              const _SectionHeader(title: 'Performance & Frame Rate', icon: Icons.speed_rounded),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 24,
                enableBlur: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: _GlowingIcon(icon: Icons.speed_rounded, color: accent),
                      title: const Text('High Refresh Rate (90Hz / 120Hz)',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: const Text('Enable compact 90 & 120 FPS display modes'),
                      value: themeProvider.isHighFpsEnabled,
                      activeColor: accent,
                      onChanged: (_) => themeProvider.toggleHighFps(),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const _GlowingIcon(icon: Icons.bolt_rounded, color: AppColors.amber),
                      title: const Text('Low-End Device Optimization',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: const Text('Bypass backdrop blurs for zero-lag performance'),
                      value: themeProvider.isLowEndMode,
                      activeColor: AppColors.amber,
                      onChanged: (_) => themeProvider.toggleLowEndMode(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              const _SectionHeader(title: 'Financial Engine Targets', icon: Icons.track_changes_rounded),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 24,
                enableBlur: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    BouncyTap(
                      onTap: () => BudgetModal.show(context),
                      child: ListTile(
                        leading: const _GlowingIcon(icon: Icons.track_changes_rounded, color: AppColors.amber),
                        title: const Text('Monthly Budget Target',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                          'Currently \u20B9${expenseProvider.monthlyBudget.toStringAsFixed(0)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _BadgePill(
                              text: '\u20B9${expenseProvider.monthlyBudget.toStringAsFixed(0)}',
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    BouncyTap(
                      onTap: () {
                        CsvExporter.exportAndShareExpenses(
                          viewSize: MediaQuery.sizeOf(context),
                          expenses: expenseProvider.expenses,
                          month: expenseProvider.selectedMonth,
                        );
                      },
                      child: const ListTile(
                        leading: _GlowingIcon(icon: Icons.ios_share_rounded, color: AppColors.cyan),
                        title: Text('Export CSV Report',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('Generate CSV backup of transaction log'),
                        trailing: Icon(Icons.download_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              const _SectionHeader(title: 'Backend Infrastructure', icon: Icons.dns_rounded),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 24,
                enableBlur: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    BouncyTap(
                      onTap: _configureApi,
                      child: ListTile(
                        leading: _GlowingIcon(icon: Icons.dns_rounded, color: accent),
                        title: const Text('Paisio Cloud REST API',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                          DioClient.instance.baseUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: _BadgePill(
                          text: expenseProvider.errorMessage == null
                              ? 'Online SSL'
                              : 'Set up',
                          color: AppColors.income,
                        ),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    const ListTile(
                      leading: _GlowingIcon(icon: Icons.lock_rounded, color: AppColors.income),
                      title: Text('JWT Interceptor & Refresher',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('Automatic 401 token refresh queue'),
                      trailing: _BadgePill(text: 'Active', color: AppColors.income),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              const _SectionHeader(title: 'Account & Session', icon: Icons.person_rounded),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 24,
                enableBlur: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    BouncyTap(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()),
                      ),
                      child: ListTile(
                        leading: _GlowingIcon(icon: Icons.person_rounded, color: accent),
                        title: const Text('Account Profile & Details',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: const Text('View account stats & edit profile'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    BouncyTap(
                      onTap: () => _confirmLogout(context),
                      child: const ListTile(
                        leading: _GlowingIcon(icon: Icons.logout_rounded, color: AppColors.rose),
                        title: Text('Log Out of Account',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.rose)),
                        subtitle: Text('End current session on this device'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Application Version & Credits (Beta v1)
              Center(
                child: Column(
                  children: [
                    const PaisioLogo(size: 52, showText: false),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Paisio v1.0',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            'BETA VERSION 1',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Engineered by Vivek Aajara',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return Row(
      children: [
        Icon(icon, size: 16, color: accent),
        const SizedBox(width: 6),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _GlowingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _GlowingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.30),
        ),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}

class _BadgePill extends StatelessWidget {
  final String text;
  final Color color;

  const _BadgePill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: 0.28),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
