import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/storage/secure_storage_service.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../auth/auth_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    final nameCtrl = TextEditingController(
        text: user?.username.isNotEmpty == true ? user!.username : 'Vivek Aajara');
    final emailCtrl = TextEditingController(
        text: user?.email.isNotEmpty == true
            ? user!.email.replaceAll('@ledgerly.app', '@paisio.app')
            : 'vivek@paisio.app');

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile Details'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Username / Display Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save Profile'),
          ),
        ],
      ),
    );

    if (updated == true && nameCtrl.text.trim().isNotEmpty) {
      await SecureStorageService.instance.saveUser(
        username: nameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
      );
      if (context.mounted) {
        await authProvider.checkAuthStatus();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile details updated successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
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
    final accent = AppColors.accent(isDark);
    final authProvider = context.watch<AuthProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    final user = authProvider.currentUser;
    final displayUsername = user?.username.isNotEmpty == true
        ? user!.username
        : 'Vivek Aajara';
    final displayEmail = (user?.email.isNotEmpty == true
            ? user!.email
            : 'vivek@paisio.app')
        .replaceAll('@ledgerly.app', '@paisio.app');

    final expensesCount = expenseProvider.expenses
        .where((e) => e.transactionType == 'expense')
        .length;
    final incomeCount = expenseProvider.expenses
        .where((e) => e.transactionType == 'income')
        .length;
    final netBalance = expenseProvider.summary?.balance ?? 0.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Account & Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded),
            tooltip: 'Edit Profile',
            onPressed: () => _showEditProfileDialog(context),
          ),
          const SizedBox(width: 8),
        ],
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
              // Avatar & User Details Hero Card
              GlassCard(
                borderRadius: 26,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: accent.withValues(alpha: 0.16),
                          child: Text(
                            displayUsername[0].toUpperCase(),
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: AppColors.income,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_user_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      displayUsername,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayEmail,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.income.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.income.withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Text(
                            '• Active JWT Isolated Session',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.income,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.edit_rounded, size: 14),
                          label: const Text('Edit', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                          onPressed: () => _showEditProfileDialog(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Account Statistics 2x2 Grid
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_downward_rounded,
                              color: AppColors.expense, size: 20),
                          const SizedBox(height: 8),
                          Text(
                            '$expensesCount',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Expenses Logged',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_upward_rounded,
                              color: AppColors.income, size: 20),
                          const SizedBox(height: 8),
                          Text(
                            '$incomeCount',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Income Logged',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.account_balance_wallet_rounded,
                              color: netBalance >= 0 ? AppColors.emerald : AppColors.rose,
                              size: 20),
                          const SizedBox(height: 8),
                          Text(
                            formatCompactINR(netBalance),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: netBalance >= 0 ? AppColors.emerald : AppColors.rose,
                            ),
                          ),
                          Text(
                            'Net Account Balance',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.currency_rupee_rounded,
                              color: AppColors.amber, size: 20),
                          const SizedBox(height: 8),
                          Text(
                            'INR (\u20B9)',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Base Currency',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const DayNightThemeSelectorCard(),
              const SizedBox(height: 20),

              // Profile Details Card
              Text(
                'Personal Identity',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              GlassCard(
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.person_outline_rounded, color: accent),
                      title: const Text('Username'),
                      subtitle: Text(displayUsername),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        onPressed: () => _showEditProfileDialog(context),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading:
                          const Icon(Icons.email_outlined, color: AppColors.cyan),
                      title: const Text('Email Address'),
                      subtitle: Text(displayEmail),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        onPressed: () => _showEditProfileDialog(context),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    const ListTile(
                      leading:
                          Icon(Icons.security_rounded, color: AppColors.amber),
                      title: Text('Security & Encryption'),
                      subtitle: Text('JWT Auth • AES Secure Storage'),
                      trailing: Icon(Icons.shield_outlined, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Performance & Device Hardware Optimization Options
              Text(
                'Performance & Refresh Rate Optimization',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              GlassCard(
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.speed_rounded, color: AppColors.cyan),
                      title: const Text('High Refresh Rate (90Hz / 120Hz)',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Enable ultra-compact 90 & 120 FPS display modes'),
                      value: themeProvider.isHighFpsEnabled,
                      activeColor: accent,
                      onChanged: (_) => themeProvider.toggleHighFps(),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      secondary: const Icon(Icons.bolt_rounded, color: AppColors.amber),
                      title: const Text('Low-End Device Optimization',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Bypass heavy backdrop blurs for zero-lag performance'),
                      value: themeProvider.isLowEndMode,
                      activeColor: AppColors.amber,
                      onChanged: (_) => themeProvider.toggleLowEndMode(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // High-Contrast Sign Out Button (crisp white text on crimson)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => _confirmLogout(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.expense,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded,
                      size: 20, color: Colors.white),
                  label: const Text(
                    'Log Out of Account',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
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
