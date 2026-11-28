import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/ambient_circle_background.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../budget/budget_modal.dart';
import '../categories/category_modal.dart';
import '../expenses/add_edit_expense_modal.dart';
import '../transactions/transactions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _touchedPieIndex = -1;

  Future<void> _selectMonth() async {
    final expenseProvider = context.read<ExpenseProvider>();
    final current = expenseProvider.selectedMonth;

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      expenseProvider.setMonth(picked);
    }
  }

  Color _getCategoryColor(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'groceries':
        return AppColors.emerald;
      case 'transport':
        return AppColors.cyan;
      case 'utilities':
        return AppColors.amber;
      case 'shopping':
        return AppColors.indigo;
      case 'health':
        return AppColors.rose;
      case 'dining out':
      default:
        return const Color(0xFFF97316);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final user = authProvider.currentUser;
    final summary = expenseProvider.summary;
    final totalSpent = summary?.total ?? 0.0;
    final totalIncome = summary?.incomeTotal ?? 0.0;
    final netBalance = summary?.balance ?? (totalIncome - totalSpent);
    final totalCount = summary?.count ?? 0;
    final byCat = summary?.byCategory ?? [];

    final topCategory = byCat.isNotEmpty ? byCat.first.category : 'N/A';

    return Scaffold(
      body: AmbientCircleBackground(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: expenseProvider.fetchData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (expenseProvider.isOffline ||
                      expenseProvider.errorMessage != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        expenseProvider.errorMessage ??
                            'Offline mode: showing your last synced data.',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (expenseProvider.isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(),
                    ),
                  // Top Bar: Date Badge, App Logo, Month Picker & Sun/Moon Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const LedgerlyLogo(size: 42),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.emerald.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  formatDateHeader(DateTime.now()),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.emerald,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Overview for ${user?.username ?? 'Vivek'}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            icon: const Icon(Icons.calendar_month_rounded,
                                size: 18),
                            tooltip: 'Select Month',
                            onPressed: _selectMonth,
                          ),
                          const SizedBox(width: 6),
                          const SunMoonToggle(),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Financial Engine Liquid Glass Hero Card (Matches Django & React Dashboard)
                  GlassCard(
                    borderRadius: 32,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: (netBalance >= 0 ? AppColors.emerald : AppColors.rose).withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    netBalance >= 0 ? Icons.account_balance_wallet_rounded : Icons.warning_amber_rounded,
                                    size: 16,
                                    color: netBalance >= 0 ? AppColors.emerald : AppColors.rose,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Net Balance',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () => BudgetModal.show(context),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.amber.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.track_changes_rounded,
                                        size: 14, color: AppColors.amber),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Target: ${formatCompactINR(expenseProvider.monthlyBudget)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.amber,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Giant Formatted Net Balance with CountUp Animation
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.0, end: netBalance),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, val, _) {
                            final isPos = val >= 0;
                            return Text(
                              '${isPos ? '' : '-'}${formatINR(val.abs())}',
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                                color: isPos ? AppColors.emerald : AppColors.rose,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        // Income and Expense Dual Breakdown Row
                        Row(
                          children: [
                            // Income Box
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.emerald.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.emerald.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.arrow_upward_rounded, size: 14, color: AppColors.emerald),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Income',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatINR(totalIncome),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.emerald,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Spent Box
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.rose.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.rose.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.arrow_downward_rounded, size: 14, color: AppColors.rose),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Spent',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatINR(totalSpent),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.rose,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Action Shortcuts
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () =>
                                    AddEditExpenseModal.show(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.emerald,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('+ Add Transaction'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const TransactionsScreen(),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.receipt_long_rounded,
                                    size: 18),
                                label: const Text('Transactions'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fade().scale(duration: 400.ms),
                  const SizedBox(height: 20),

                  // Metrics Row
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          title: 'Total Tx',
                          value: '$totalCount',
                          icon: Icons.swap_horiz_rounded,
                          color: AppColors.cyan,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          title: 'Categories',
                          value: '${categoryProvider.categories.length}',
                          icon: Icons.category_rounded,
                          color: AppColors.indigo,
                          onTap: () => CategoryModal.show(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          title: 'Top Category',
                          value: topCategory,
                          icon: Icons.local_fire_department_rounded,
                          color: AppColors.rose,
                          isPill: true,
                        ),
                      ),
                    ],
                  ).animate().fade(delay: 100.ms),
                  const SizedBox(height: 24),

                  // Interactive Spending Mix (Doughnut Chart)
                  Text(
                    'Interactive Spending Mix',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GlassCard(
                    borderRadius: 28,
                    padding: const EdgeInsets.all(20),
                    child: byCat.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 36),
                            child: Center(
                              child: Text(
                                  'No expense data available for this month.'),
                            ),
                          )
                        : Column(
                            children: [
                              SizedBox(
                                height: 200,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    PieChart(
                                      PieChartData(
                                        pieTouchData: PieTouchData(
                                          touchCallback:
                                              (FlTouchEvent event, res) {
                                            setState(() {
                                              if (!event
                                                      .isInterestedForInteractions ||
                                                  res == null ||
                                                  res.touchedSection == null) {
                                                _touchedPieIndex = -1;
                                                return;
                                              }
                                              _touchedPieIndex = res
                                                  .touchedSection!
                                                  .touchedSectionIndex;
                                            });
                                          },
                                        ),
                                        borderData: FlBorderData(show: false),
                                        sectionsSpace: 3,
                                        centerSpaceRadius: 65,
                                        sections: [
                                          for (var i = 0;
                                              i < byCat.length;
                                              i++) ...[
                                            (() {
                                              final c = byCat[i];
                                              final isTouched =
                                                  i == _touchedPieIndex;
                                              final color =
                                                  _getCategoryColor(c.category);
                                              final pct = totalSpent > 0
                                                  ? (c.total / totalSpent * 100)
                                                      .round()
                                                  : 0;

                                              return PieChartSectionData(
                                                color: color,
                                                value: c.total,
                                                title: isTouched ? '$pct%' : '',
                                                radius: isTouched ? 38.0 : 30.0,
                                                titleStyle: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              );
                                            })(),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'TOTAL',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          formatCompactINR(totalSpent),
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Legend
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: byCat.map((c) {
                                  final color = _getCategoryColor(c.category);
                                  final pct = totalSpent > 0
                                      ? (c.total / totalSpent * 100).round()
                                      : 0;

                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        c.category,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '$pct%',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: color,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                  ).animate().fade(delay: 200.ms),
                  const SizedBox(height: 24),

                  // Category Insights Progress Bars
                  Text(
                    'Category Insights',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  for (final c in byCat) ...[
                    (() {
                      final color = _getCategoryColor(c.category);
                      final pct = totalSpent > 0 ? (c.total / totalSpent) : 0.0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.04)
                              : Colors.black.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.06)
                                : Colors.black.withOpacity(0.06),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      c.category,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${formatINR(c.total)} (${(pct * 100).round()}%)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 6,
                                color: color,
                                backgroundColor:
                                    isDark ? Colors.white12 : Colors.black12,
                              ),
                            ),
                          ],
                        ),
                      );
                    })(),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddEditExpenseModal.show(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Expense'),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isPill;
  final VoidCallback? onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isPill = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          isPill
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                )
              : Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ],
      ),
    );
  }
}
