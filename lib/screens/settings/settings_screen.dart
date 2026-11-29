import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/expense_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/csv_exporter.dart';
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
    final themeProvider = context.watch<ThemeProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings & Workspace',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme Mode Preference
            Text(
              'Appearance & Visuals',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: const SunMoonToggle(),
                title: const Text('Color Theme Mode'),
                subtitle: Text(
                  themeProvider.isDarkMode
                      ? 'Obsidian Dark Theme'
                      : 'Frosted Crystal Light Theme',
                ),
                trailing: Switch(
                  value: themeProvider.isDarkMode,
                  activeColor: AppColors.emerald,
                  onChanged: (_) => themeProvider.toggleTheme(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Financial Preferences
            Text(
              'Financial Engine Targets',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.track_changes_rounded,
                        color: AppColors.amber),
                    title: const Text('Monthly Budget Target'),
                    subtitle: Text(
                      'Currently ₹${expenseProvider.monthlyBudget.toStringAsFixed(0)}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => BudgetModal.show(context),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading:
                        const Icon(Icons.share_rounded, color: AppColors.cyan),
                    title: const Text('Export CSV Report'),
                    subtitle:
                        const Text('Generate CSV backup of transaction log'),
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
            const SizedBox(height: 24),

            // Backend Infrastructure
            Text(
              'Backend Infrastructure',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  ListTile(
                    leading:
                        const Icon(Icons.dns_rounded, color: AppColors.indigo),
                    title: const Text('Django REST Framework API'),
                    subtitle: Text(DioClient.instance.baseUrl),
                    onTap: _configureApi,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        expenseProvider.errorMessage == null
                            ? 'Ready'
                            : 'Set up',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.emerald,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  const ListTile(
                    leading: Icon(Icons.lock_rounded, color: AppColors.emerald),
                    title: Text('JWT Interceptor & Refresher'),
                    subtitle: Text('Automatic 401 token refresh queue'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Application Version & Credits
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.emerald,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Paisio v2.4',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Engineered by Vivek Aajara',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
