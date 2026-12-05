import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/expense_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../budget/budget_modal.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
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
              Text(
                'Appearance & Visuals',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 22,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: const SunMoonToggle(),
                  title: const Text('Color Theme Mode',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    themeProvider.isDarkMode
                        ? 'Obsidian Night Theme'
                        : 'Frosted Crystal Day Theme',
                  ),
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    activeColor: accent,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              Text(
                'Performance & Frame Rate Optimization',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.speed_rounded, color: AppColors.cyan),
                      title: const Text('High Refresh Rate (90Hz / 120Hz)',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('Enable compact 90 & 120 FPS display modes'),
                      value: themeProvider.isHighFpsEnabled,
                      activeColor: accent,
                      onChanged: (_) => themeProvider.toggleHighFps(),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.bolt_rounded, color: AppColors.amber),
                      title: const Text('Low-End Device Optimization',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('Bypass backdrop blurs for zero-lag performance'),
                      value: themeProvider.isLowEndMode,
                      activeColor: AppColors.amber,
                      onChanged: (_) => themeProvider.toggleLowEndMode(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              Text(
                'Financial Engine Targets',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.track_changes_rounded,
                          color: AppColors.amber),
                      title: const Text('Monthly Budget Target',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        'Currently \u20B9${expenseProvider.monthlyBudget.toStringAsFixed(0)}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => BudgetModal.show(context),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.ios_share_rounded,
                          color: AppColors.cyan),
                      title: const Text('Export CSV Report',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Generate CSV backup of transaction log'),
                      trailing: const Icon(Icons.download_rounded),
                      onTap: () {
                        CsvExporter.exportAndShareExpenses(
                          expenses: expenseProvider.expenses,
                          month: expenseProvider.selectedMonth,
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              Text(
                'Backend Infrastructure',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.dns_rounded, color: accent),
                      title: const Text('Paisio Cloud REST API',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        DioClient.instance.baseUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: _configureApi,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.income.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          expenseProvider.errorMessage == null
                              ? 'Ready'
                              : 'Set up',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.income,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    const ListTile(
                      leading:
                          Icon(Icons.lock_rounded, color: AppColors.income),
                      title: Text('JWT Interceptor & Refresher',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Automatic 401 token refresh queue'),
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
                            color: accent.withValues(alpha: isDark ? 0.16 : 0.12),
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
