import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/summary_model.dart';
import '../../providers/expense_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/glass_card.dart';

/// Helper class for exact pie chart analytics mathematics.
class AnalyticsMath {
  /// Calculates integer percentages using the Largest Remainder Method (Hare-Niemeyer).
  /// Mathematically guarantees that the total sum of percentages across all items equals EXACTLY 100%.
  static Map<String, int> computeExactPercentages(List<CategorySummary> list) {
    if (list.isEmpty) return {};
    final double totalSum = list.fold(0.0, (sum, c) => sum + c.total);
    if (totalSum <= 0) return {for (var c in list) c.category: 0};

    final Map<String, double> remainders = {};
    final Map<String, int> flooredPcts = {};
    int sumFloored = 0;

    for (final c in list) {
      final raw = (c.total / totalSum) * 100.0;
      final floored = raw.floor();
      flooredPcts[c.category] = floored;
      remainders[c.category] = raw - floored;
      sumFloored += floored;
    }

    int pointsToDistribute = 100 - sumFloored;
    final sortedByRemainder = list.toList()
      ..sort((a, b) =>
          (remainders[b.category] ?? 0).compareTo(remainders[a.category] ?? 0));

    final Map<String, int> result = Map.from(flooredPcts);
    for (int i = 0; i < pointsToDistribute && i < sortedByRemainder.length; i++) {
      final cat = sortedByRemainder[i].category;
      result[cat] = (result[cat] ?? 0) + 1;
    }

    return result;
  }
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedPieIndex = -1;
  String _selectedAnalyticsType = 'expense'; // 'expense' or 'income'

  Color _getCategoryColor(String categoryName, String type) {
    if (type == 'income') {
      switch (categoryName.toLowerCase()) {
        case 'salary':
          return AppColors.emerald;
        case 'freelance':
          return AppColors.cyan;
        case 'investments':
          return AppColors.teal;
        default:
          return AppColors.income;
      }
    }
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
    final accent = AppColors.accent(isDark);
    final expenseProvider = context.watch<ExpenseProvider>();

    final summary = expenseProvider.summary;
    final rawExpenses = expenseProvider.expenses;

    final double totalIncome = summary?.incomeTotal ??
        rawExpenses
            .where((e) => e.transactionType == 'income')
            .fold(0.0, (sum, e) => sum + e.amount);

    final double totalSpent = summary?.expenseTotal ??
        rawExpenses
            .where((e) => e.transactionType != 'income')
            .fold(0.0, (sum, e) => sum + e.amount);

    final double netBalance = summary?.balance ?? (totalIncome - totalSpent);

    final budget = expenseProvider.monthlyBudget;
    final budgetRatio = budget > 0 ? (totalSpent / budget) : 0.0;
    final isOver = budget > 0 && totalSpent > budget;

    final int savingsRate = totalIncome > 0
        ? (((totalIncome - totalSpent) / totalIncome) * 100).clamp(0, 100).round()
        : 0;

    // Filter categories strictly by active analytics type (Expense vs Income)
    List<CategorySummary> rawCategorySummaries = summary?.byCategory ?? [];

    if (rawCategorySummaries.isEmpty && rawExpenses.isNotEmpty) {
      // Build fallback category summaries from local expenses list if summary.byCategory is empty
      final Map<String, double> catTotals = {};
      final Map<String, int> catCounts = {};

      final targetType = _selectedAnalyticsType;
      for (final e in rawExpenses) {
        final matchesType = targetType == 'income'
            ? e.transactionType == 'income'
            : e.transactionType != 'income';
        if (matchesType) {
          catTotals[e.categoryName] =
              (catTotals[e.categoryName] ?? 0.0) + e.amount;
          catCounts[e.categoryName] = (catCounts[e.categoryName] ?? 0) + 1;
        }
      }

      rawCategorySummaries = catTotals.entries
          .map((entry) => CategorySummary(
                category: entry.key,
                transactionType: targetType,
                total: entry.value,
                count: catCounts[entry.key] ?? 1,
              ))
          .toList();
    }

    final activeCategorySummaries = rawCategorySummaries.where((c) {
      if (_selectedAnalyticsType == 'income') {
        return c.transactionType == 'income';
      } else {
        return c.transactionType != 'income';
      }
    }).toList();

    final activeTotalSum = activeCategorySummaries.fold(
        0.0, (sum, c) => sum + c.total);

    // Guaranteed 100% total percentages math dictionary
    final percentageMap = AnalyticsMath.computeExactPercentages(activeCategorySummaries);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Financial Analytics & Insights',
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
              // Executive Financial Snapshot Cards
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Net Balance',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 4),
                          Text(
                            formatINR(netBalance),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: netBalance >= 0
                                  ? AppColors.emerald
                                  : AppColors.rose,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Income',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 4),
                          Text(
                            formatINR(totalIncome),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.income),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Spent',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 4),
                          Text(
                            formatINR(totalSpent),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.expense),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Savings Rate & Monthly Target Utilization Card
              GlassCard(
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.savings_rounded,
                                color: AppColors.income, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Savings Rate',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.income.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$savingsRate% saved',
                            style: const TextStyle(
                              color: AppColors.income,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isOver
                              ? '⚠️ Budget Alert: Exceeded!'
                              : 'Monthly Budget Utilization',
                          style: TextStyle(
                            color: isOver
                                ? AppColors.rose
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${(budgetRatio * 100).round()}% used',
                          style: TextStyle(
                            color: isOver ? AppColors.rose : AppColors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: budgetRatio.clamp(0.0, 1.0),
                        minHeight: 8,
                        color: isOver ? AppColors.rose : AppColors.amber,
                        backgroundColor:
                            isDark ? Colors.white12 : Colors.black12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${formatINR(totalSpent)} spent of ${formatINR(budget)} limit',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Segmented Switcher for Expense Breakdown vs Income Breakdown
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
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
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedAnalyticsType = 'expense';
                            _touchedPieIndex = -1;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedAnalyticsType == 'expense'
                                ? AppColors.expense.withValues(alpha: 0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedAnalyticsType == 'expense'
                                  ? AppColors.expense.withValues(alpha: 0.55)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.pie_chart_rounded,
                                size: 16,
                                color: _selectedAnalyticsType == 'expense'
                                    ? AppColors.expense
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Expenses Spending Mix',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: _selectedAnalyticsType == 'expense'
                                      ? AppColors.expense
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedAnalyticsType = 'income';
                            _touchedPieIndex = -1;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedAnalyticsType == 'income'
                                ? AppColors.income.withValues(alpha: 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedAnalyticsType == 'income'
                                  ? AppColors.income.withValues(alpha: 0.50)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 16,
                                color: _selectedAnalyticsType == 'income'
                                    ? AppColors.income
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Income Distribution',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: _selectedAnalyticsType == 'income'
                                      ? AppColors.income
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Spending Mix Doughnut Chart Card (Guaranteed 100% Total)
              GlassCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(20),
                child: activeCategorySummaries.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: Center(
                          child: Text(
                            _selectedAnalyticsType == 'income'
                                ? 'No income data recorded for this month.'
                                : 'No expense data recorded for this month.',
                            style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedAnalyticsType == 'income'
                                    ? 'Income Categories'
                                    : 'Expense Breakdown',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Total: 100%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: accent,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 220,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                PieChart(
                                  PieChartData(
                                    pieTouchData: PieTouchData(
                                      touchCallback: (FlTouchEvent event, res) {
                                        setState(() {
                                          if (!event
                                                  .isInterestedForInteractions ||
                                              res == null ||
                                              res.touchedSection == null) {
                                            _touchedPieIndex = -1;
                                            return;
                                          }
                                          _touchedPieIndex = res.touchedSection!
                                              .touchedSectionIndex;
                                        });
                                      },
                                    ),
                                    borderData: FlBorderData(show: false),
                                    sectionsSpace: 3,
                                    centerSpaceRadius: 68,
                                    sections: [
                                      for (var i = 0;
                                          i < activeCategorySummaries.length;
                                          i++) ...[
                                        (() {
                                          final c = activeCategorySummaries[i];
                                          final isTouched =
                                              i == _touchedPieIndex;
                                          final color = _getCategoryColor(
                                              c.category,
                                              _selectedAnalyticsType);
                                          final pct =
                                              percentageMap[c.category] ?? 0;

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
                                      _selectedAnalyticsType == 'income'
                                          ? 'TOTAL INCOME'
                                          : 'TOTAL SPENT',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      formatCompactINR(activeTotalSum),
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Category Legend Badges
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: activeCategorySummaries.map((c) {
                              final color = _getCategoryColor(
                                  c.category, _selectedAnalyticsType);
                              final pct = percentageMap[c.category] ?? 0;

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
                                      borderRadius: BorderRadius.circular(8),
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
              ),
              const SizedBox(height: 24),

              // Category Breakdown Progress Bars
              Text(
                _selectedAnalyticsType == 'income'
                    ? 'Income Streams'
                    : 'Category Breakdown',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (activeCategorySummaries.isEmpty)
                Text(
                  'No categories available for breakdown.',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                )
              else
                for (final c in activeCategorySummaries) ...[
                  (() {
                    final color = _getCategoryColor(
                        c.category, _selectedAnalyticsType);
                    final pctInt = percentageMap[c.category] ?? 0;
                    final pctFraction = activeTotalSum > 0
                        ? (c.total / activeTotalSum)
                        : 0.0;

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
                                '${formatINR(c.total)} ($pctInt%)',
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
                              value: pctFraction.clamp(0.0, 1.0),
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
            ],
          ),
        ),
      ),
    );
  }
}
