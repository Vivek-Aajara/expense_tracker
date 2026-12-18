import 'package:fl_chart/fl_chart.dart';
import 'package:expense_tracker/core/theme/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../budget/budget_modal.dart';
import '../../models/category.dart';
import '../../models/summary_model.dart';
import '../../providers/expense_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/paiso_card.dart';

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
    for (int i = 0;
        i < pointsToDistribute && i < sortedByRemainder.length;
        i++) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
    final savings =
        totalIncome == 0 ? '—' : '${(netBalance * 100 / totalIncome).round()}%';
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

    final activeTotalSum =
        activeCategorySummaries.fold(0.0, (sum, c) => sum + c.total);

    activeCategorySummaries.sort((a, b) => b.total.compareTo(a.total));
    final percentages =
        AnalyticsMath.computeExactPercentages(activeCategorySummaries);
    final income = _selectedAnalyticsType == 'income';
    final selected = _touchedPieIndex >= 0 &&
            _touchedPieIndex < activeCategorySummaries.length
        ? activeCategorySummaries[_touchedPieIndex]
        : null;
    final hue = HSLColor.fromColor(colors.primary);
    Color slice(int i) => i == 0
        ? colors.primary
        : i == 1
            ? Color.lerp(colors.tertiaryContainer, colors.primaryContainer,
                theme.brightness == Brightness.dark ? .46 : .28)!
            : hue
                .withHue((hue.hue + 137.5 * i) % 360)
                .withSaturation(.52)
                .withLightness(theme.brightness == Brightness.dark ? .68 : .41)
                .toColor();
    Widget metric(String label, String amount) => Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 5),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(amount, style: theme.textTheme.titleLarge)),
          ],
        ));
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: SafeArea(
          child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 790),
          child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                Text(
                    DateFormat('MMMM yyyy')
                        .format(expenseProvider.selectedMonth),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 14),
                PaisoCard(
                    child: Column(children: [
                  Row(children: [
                    metric('Income', formatINR(totalIncome)),
                    const SizedBox(width: 12),
                    metric('Spent', formatINR(totalSpent))
                  ]),
                  const Divider(height: 32),
                  Row(children: [
                    metric('Balance', formatINR(netBalance)),
                    const SizedBox(width: 12),
                    metric('Savings rate', savings)
                  ]),
                  const SizedBox(height: 18),
                  InkWell(
                      onTap: () => BudgetModal.show(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              budget <= 0
                                  ? 'Set a monthly budget'
                                  : '${(totalSpent * 100 / budget).round()}% of ${formatINR(budget)} budget used',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: budget > 0 && totalSpent > budget
                                      ? colors.error
                                      : colors.primary)),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                              value: budget > 0
                                  ? (totalSpent / budget).clamp(0.0, 1.0)
                                  : 0,
                              backgroundColor: colors.surfaceContainerLow,
                              color: budget > 0 && totalSpent > budget
                                  ? colors.error
                                  : colors.primary,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(6)),
                        ],
                      )),
                ])),
                const SizedBox(height: 20),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'expense', label: Text('Expenses')),
                    ButtonSegment(value: 'income', label: Text('Income')),
                  ],
                  selected: {_selectedAnalyticsType},
                  onSelectionChanged: (choice) => setState(() {
                    _selectedAnalyticsType = choice.first;
                    _touchedPieIndex = -1;
                  }),
                ),
                const SizedBox(height: 14),
                PaisoCard(
                  child: activeTotalSum <= 0
                      ? Text(income
                          ? 'No income this month.'
                          : 'No expenses this month.')
                      : Column(children: [
                          SizedBox(
                              height: 216,
                              child:
                                  Stack(alignment: Alignment.center, children: [
                                PieChart(PieChartData(
                                  pieTouchData: PieTouchData(
                                      touchCallback: (event, response) {
                                    final index =
                                        event.isInterestedForInteractions
                                            ? response?.touchedSection
                                                    ?.touchedSectionIndex ??
                                                -1
                                            : -1;
                                    if (index != _touchedPieIndex) {
                                      setState(() => _touchedPieIndex = index);
                                    }
                                  }),
                                  centerSpaceRadius: 66,
                                  sectionsSpace: 3,
                                  borderData: FlBorderData(show: false),
                                  sections: [
                                    for (var i = 0;
                                        i < activeCategorySummaries.length;
                                        i++)
                                      PieChartSectionData(
                                          color: slice(i),
                                          value:
                                              activeCategorySummaries[i].total,
                                          radius:
                                              i == _touchedPieIndex ? 34 : 26,
                                          showTitle: false),
                                  ],
                                )),
                                IgnorePointer(
                                    child: SizedBox(
                                        width: 110,
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                  selected == null
                                                      ? (income
                                                          ? 'Income'
                                                          : 'Spent')
                                                      : CategoryEmojiHelper
                                                          .getCleanName(selected
                                                              .category),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.bodySmall),
                                              FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                      formatINR(
                                                          selected?.total ??
                                                              activeTotalSum),
                                                      style: theme.textTheme
                                                          .titleMedium)),
                                            ]))),
                              ])),
                          for (final (i, item)
                              in activeCategorySummaries.indexed)
                            InkWell(
                              onTap: () => setState(() => _touchedPieIndex =
                                  _touchedPieIndex == i ? -1 : i),
                              child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  child: Row(children: [
                                    Icon(Icons.circle,
                                        color: slice(i), size: 12),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Text(
                                            CategoryEmojiHelper.getCleanName(
                                                item.category),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: item == selected
                                                ? theme.textTheme.titleSmall
                                                : theme.textTheme.bodyMedium)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: FittedBox(
                                            alignment: Alignment.centerRight,
                                            fit: BoxFit.scaleDown,
                                            child: Text(formatINR(item.total),
                                                style: theme
                                                    .textTheme.titleSmall))),
                                    SizedBox(
                                        width: 50,
                                        child: Text(
                                            '${percentages[item.category]}%',
                                            textAlign: TextAlign.end,
                                            style: theme.textTheme.bodySmall)),
                                  ])),
                            ),
                        ]),
                ),
              ]),
        ),
      )),
    );
  }
}
