import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/category.dart';
import '../../models/expense_model.dart';
import '../../models/summary_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../budget/budget_modal.dart';
import '../expenses/add_edit_expense_modal.dart';
import '../profile/profile_screen.dart';
import '../transactions/transactions_screen.dart';
import 'csv_modal.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onViewAll;

  const DashboardScreen({super.key, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<ExpenseProvider>();
    final categories = context.watch<CategoryProvider>();
    final summary = expenses.summary;
    final totalSpent = summary?.expenseTotal ?? 0.0;
    final totalIncome = summary?.incomeTotal ?? 0.0;
    final balance = summary?.balance ?? (totalIncome - totalSpent);
    final budget = expenses.monthlyBudget;
    final spentRatio =
        budget == 0 ? 0.0 : (totalSpent / budget).clamp(0.0, 1.0).toDouble();
    final top = summary?.byCategory.isNotEmpty == true
        ? summary!.byCategory.first
        : null;
    final monthText = DateFormat('MMMM yyyy').format(expenses.selectedMonth);
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: _PressableButton(
        label: 'Add transaction',
        icon: Icons.add_rounded,
        onPressed: () => AddEditExpenseModal.show(context),
      ),
      body: SafeArea(
        bottom: isWide,
        child: RefreshIndicator(
          onRefresh: expenses.fetchData,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            padding: EdgeInsets.fromLTRB(16, 14, 16, isWide ? 40 : 168),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1380),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      month: monthText,
                      onPrevious: () => expenses.changeMonth(-1),
                      onNext: () => expenses.changeMonth(1),
                      onAdd: () => AddEditExpenseModal.show(context),
                    )
                        .animate()
                        .fadeIn(duration: 450.ms)
                        .slideY(begin: -.04, end: 0),
                    if (expenses.errorMessage != null) ...[
                      const SizedBox(height: 14),
                      _Notice(
                              message: expenses.errorMessage!,
                              retry: expenses.fetchData)
                          .animate(key: ValueKey(expenses.errorMessage))
                          .fadeIn(duration: 260.ms, curve: Curves.easeOut)
                          .slideY(
                              begin: -.16,
                              end: 0,
                              duration: 360.ms,
                              curve: Curves.easeOutCubic),
                    ],
                    const SizedBox(height: 18),
                    _SummaryStrip(
                            balance: balance,
                            income: totalIncome,
                            spent: totalSpent,
                            budget: budget)
                        .animate()
                        .fadeIn(delay: 70.ms, duration: 450.ms)
                        .slideY(begin: .04, end: 0),
                    const SizedBox(height: 16),
                    _InsightGrid(
                      transactionCount: summary?.count ?? 0,
                      categoryCount: categories.categories.length,
                      topCategory: top?.category ?? '—',
                      dailyAverage: totalSpent / DateTime.now().day,
                    )
                        .animate()
                        .fadeIn(delay: 130.ms, duration: 450.ms)
                        .slideY(begin: .04, end: 0),
                    const SizedBox(height: 16),
                    _BroLedgerCard(expenses: expenses.expenses)
                        .animate()
                        .fadeIn(delay: 160.ms, duration: 450.ms)
                        .slideY(begin: .04, end: 0),
                    const SizedBox(height: 18),
                    LayoutBuilder(builder: (context, constraints) {
                      final stack = constraints.maxWidth < 850;
                      final chart = _Panel(
                        title: 'Where the money went',
                        subtitle: 'Your expense mix for $monthText',
                        child: _CategoryBreakdown(
                            items: summary?.byCategory ?? const []),
                      );
                      final budgets = _Panel(
                        title: 'Monthly budgets',
                        subtitle: 'Keep an eye on monthly spending',
                        action: _GhostButton(
                            label: 'Edit budget',
                            onPressed: () => BudgetModal.show(context)),
                        child: _BudgetPanel(
                            ratio: spentRatio,
                            spent: totalSpent,
                            budget: budget,
                            categories: summary?.byCategory ?? const []),
                      );
                      return stack
                          ? Column(children: [
                              chart,
                              const SizedBox(height: 18),
                              budgets
                            ])
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                  Expanded(child: chart),
                                  const SizedBox(width: 18),
                                  Expanded(child: budgets)
                                ]);
                    })
                        .animate()
                        .fadeIn(delay: 190.ms, duration: 450.ms)
                        .slideY(begin: .05, end: 0),
                    const SizedBox(height: 18),
                    _Panel(
                      title: 'Recent transactions',
                      subtitle:
                          '${expenses.expenses.length} entries shown this month',
                      action: _GhostButton(
                          label: 'View all',
                          onPressed: () {
                            if (onViewAll != null) {
                              onViewAll!();
                            } else {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const TransactionsScreen(
                                          standalone: true)));
                            }
                          }),
                      child: _RecentTransactions(items: expenses.expenses),
                    )
                        .animate()
                        .fadeIn(delay: 250.ms, duration: 450.ms)
                        .slideY(begin: .05, end: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar(
      {required this.month,
      required this.onPrevious,
      required this.onNext,
      required this.onAdd});
  final String month;
  final VoidCallback onPrevious, onNext, onAdd;

  @override
  Widget build(BuildContext context) => GlassCard(
        borderRadius: 24,
        enableBlur: true,
        blurSigma: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: LayoutBuilder(builder: (context, box) {
          final compact = box.maxWidth < 760;
          final brand = const PaisioLogo(size: 38);
          final monthControl = Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withOpacity(.30))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _CircleIcon(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Previous month',
                  onPressed: onPrevious),
              SizedBox(
                  width: 132,
                  child: Center(
                      child: Text(month,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800)))),
              _CircleIcon(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Next month',
                  onPressed: onNext),
            ]),
          );

          final actions = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GhostButton(
                  label: 'Import CSV',
                  icon: Icons.file_upload_outlined,
                  onPressed: () => CsvModal.show(context),
                ),
                const SizedBox(width: 8),
                _PressableButton(
                  label: 'Add transaction',
                  icon: Icons.add_rounded,
                  onPressed: onAdd,
                ),
              ]);

          return compact
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      brand,
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.person_rounded),
                            tooltip: 'Profile & Account',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ProfileScreen()),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const SunMoonToggle(),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(child: monthControl),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _GhostButton(
                          label: 'Import CSV',
                          icon: Icons.file_upload_outlined,
                          onPressed: () => CsvModal.show(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PressableButton(
                          label: 'Add transaction',
                          icon: Icons.add_rounded,
                          onPressed: onAdd,
                        ),
                      ),
                    ],
                  ),
                ])
              : Row(children: [
                  brand,
                  const Spacer(),
                  monthControl,
                  const Spacer(),
                  actions,
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.person_rounded),
                    tooltip: 'Profile & Account',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileScreen()),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const SunMoonToggle(),
                ]);
        }),
      );
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip(
      {required this.balance,
      required this.income,
      required this.spent,
      required this.budget});
  final double balance, income, spent, budget;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final isCompact = box.maxWidth < 680;

      final balanceCard = _SummaryGlassCard(
        label: 'Balance',
        value: formatINR(balance),
        detail: 'Income minus spending',
        icon: Icons.account_balance_wallet_rounded,
        color: balance < 0 ? AppColors.expense : AppColors.primary,
        large: true,
      );

      final incomeCard = _SummaryGlassCard(
        label: 'Income',
        value: formatINR(income),
        detail: 'Money this month',
        icon: Icons.south_west_rounded,
        color: AppColors.income,
      );

      final spentCard = _SummaryGlassCard(
        label: 'Spent',
        value: formatINR(spent),
        detail: 'Total expenses',
        icon: Icons.north_east_rounded,
        color: AppColors.expense,
      );

      final savingsRate = income == 0
          ? '—'
          : '${(((income - spent) / income) * 100).round()}%';
      final savingsCard = _SummaryGlassCard(
        label: 'Savings Rate',
        value: savingsRate,
        detail: '${formatINR(budget)} monthly budget',
        icon: Icons.savings_rounded,
        color: AppColors.cyan,
      );

      if (isCompact) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: balanceCard),
                const SizedBox(width: 10),
                Expanded(child: incomeCard),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: spentCard),
                const SizedBox(width: 10),
                Expanded(child: savingsCard),
              ],
            ),
          ],
        );
      }

      return Row(
        children: [
          Expanded(flex: 13, child: balanceCard),
          const SizedBox(width: 10),
          Expanded(flex: 10, child: incomeCard),
          const SizedBox(width: 10),
          Expanded(flex: 10, child: spentCard),
          const SizedBox(width: 10),
          Expanded(flex: 10, child: savingsCard),
        ],
      );
    });
  }
}

class _SummaryGlassCard extends StatelessWidget {
  const _SummaryGlassCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
    this.large = false,
  });

  final String label, value, detail;
  final IconData icon;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GlassCard(
      enableBlur: true,
      blurSigma: 16,
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: isDark
          ? const Color(0xFF10172A).withOpacity(0.65)
          : Colors.white.withOpacity(0.76),
      border: Border.all(
        color: color.withOpacity(isDark ? 0.30 : 0.22),
        width: 1.1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: large ? 24 : 20,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightGrid extends StatelessWidget {
  const _InsightGrid(
      {required this.transactionCount,
      required this.categoryCount,
      required this.topCategory,
      required this.dailyAverage});
  final int transactionCount, categoryCount;
  final String topCategory;
  final double dailyAverage;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth < 620 ? 2 : 4;
        final cards = [
          ('↔', 'Transactions', '$transactionCount', 'This month'),
          ('▦', 'Categories', '$categoryCount', 'Available'),
          ('▥', 'Top category', topCategory, 'Most spending'),
          ('◷', 'Daily average', formatINR(dailyAverage), 'Per day')
        ];
        return GridView.count(
            crossAxisCount: cols,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: cols == 2 ? 1.85 : 2.35,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: cards
                .map((c) => _Insight(
                    icon: c.$1, label: c.$2, value: c.$3, detail: c.$4))
                .toList());
      });
}

class _Insight extends StatelessWidget {
  const _Insight(
      {required this.icon,
      required this.label,
      required this.value,
      required this.detail});
  final String icon, label, value, detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BouncyTap(
      onTap: () {},
      child: GlassCard(
        borderRadius: 20,
        enableBlur: true,
        blurSigma: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.16),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.30),
                  width: 1,
                ),
              ),
              child: Text(
                icon,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    detail,
                    style: TextStyle(
                      fontSize: 10,
                      color: theme.colorScheme.onSurfaceVariant
                          .withOpacity(0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _Panel extends StatelessWidget {
  const _Panel(
      {required this.title,
      required this.subtitle,
      required this.child,
      this.action});
  final String title, subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => _HoverLift(
      lift: 3,
      child: GlassCard(
          borderRadius: 24,
          enableBlur: true,
          blurSigma: 16,
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 12,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant))
                  ])),
              if (action != null) action!
            ]),
            const SizedBox(height: 18),
            child
          ])));
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.items});
  final List<CategorySummary> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyState(
          message:
              'No spending this month. Add an expense to see the breakdown.');
    }
    final total = items.fold<double>(0, (sum, item) => sum + item.total);
    return SizedBox(
        height: 245,
        child: Row(children: [
          Expanded(
              child: PieChart(PieChartData(
                  centerSpaceRadius: 45,
                  sectionsSpace: 3,
                  sections: [
                for (var i = 0; i < items.length; i++)
                  PieChartSectionData(
                      value: items[i].total,
                      color: _colors[i % _colors.length],
                      radius: 34,
                      showTitle: false)
              ]))),
          const SizedBox(width: 16),
          Expanded(
              child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length.clamp(0, 5).toInt(),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    final emoji = CategoryEmojiHelper.getEmoji(item.category);
                    final clean = CategoryEmojiHelper.getCleanName(item.category);
                    final percent =
                        total == 0 ? 0 : (item.total / total * 100).round();
                    return Row(children: [
                      Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: _colors[i % _colors.length],
                              shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Text(emoji, style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Expanded(
                          child: Text(clean,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700))),
                      Text('$percent%',
                          style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant))
                    ]);
                  }))
        ]));
  }
}

class _BudgetPanel extends StatelessWidget {
  const _BudgetPanel(
      {required this.ratio,
      required this.spent,
      required this.budget,
      required this.categories});
  final double ratio, spent, budget;
  final List<CategorySummary> categories;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color:
                        Theme.of(context).dividerColor.withOpacity(.20))),
            child: Row(children: [
              SizedBox(
                  width: 58,
                  height: 58,
                  child: Stack(fit: StackFit.expand, children: [
                    CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 7,
                        backgroundColor: Theme.of(context)
                            .dividerColor
                            .withOpacity(.18)),
                    Center(
                        child: Text('${(ratio * 100).round()}%',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800)))
                  ])),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('${formatINR(spent)} of ${formatINR(budget)}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                        '${formatINR((budget - spent).clamp(0, double.infinity).toDouble())} left this month',
                        style: TextStyle(
                            fontSize: 12,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant))
                  ]))
            ])),
        const SizedBox(height: 16),
        if (categories.isEmpty)
          const _EmptyState(
              message:
                  'Set a budget and add transactions to track your progress.')
        else
          ...categories.take(4).map((item) {
            final emoji = CategoryEmojiHelper.getEmoji(item.category);
            final clean = CategoryEmojiHelper.getCleanName(item.category);
            final v = budget == 0
                ? 0.0
                : (item.total / budget).clamp(0.0, 1.0).toDouble();
            return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(children: [
                  Row(children: [
                    Text(emoji, style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Expanded(
                        child: Text(clean,
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700))),
                    Text(formatINR(item.total),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800))
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                          value: v,
                          minHeight: 7,
                          backgroundColor: Theme.of(context)
                              .dividerColor
                              .withOpacity(.18),
                          color: v > .8 ? AppColors.amber : AppColors.primary))
                ]));
          })
      ]);
}

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions({required this.items});
  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyState(
          message:
              'No transactions yet. Choose Add transaction to record your first one.');
    }
    return Column(
        children: items.take(5).map((item) {
      final income = item.transactionType == 'income';
      final emoji = CategoryEmojiHelper.getEmoji(item.categoryName);
      final clean = CategoryEmojiHelper.getCleanName(item.categoryName);

      return Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      color: Theme.of(context)
                          .dividerColor
                          .withOpacity(.18)))),
          child: Row(children: [
            Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (income ? AppColors.income : AppColors.expense)
                        .withOpacity(.14),
                    border: Border.all(
                      color: (income ? AppColors.income : AppColors.expense)
                          .withOpacity(.28),
                    )),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 18),
                )),
            const SizedBox(width: 11),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(item.title,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(clean,
                      style: TextStyle(
                          fontSize: 11.5,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant))
                ])),
            Text('${income ? '+' : '−'}${formatINR(item.amount)}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: income ? AppColors.income : AppColors.expense))
          ]));
    }).toList());
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => SizedBox(
      height: 190,
      child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        _EmptyStateOrb(),
        const SizedBox(height: 13),
        SizedBox(
            width: 330,
            child: Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)))
      ])));
}

class _EmptyStateOrb extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Colors.white.withOpacity(.9),
                AppColors.primary.withOpacity(.16)
              ]),
              border: Border.all(color: Colors.white.withOpacity(.7)),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withOpacity(.20),
                    blurRadius: 18,
                    spreadRadius: 2)
              ]),
          child: const Icon(Icons.pie_chart_outline_rounded,
              color: AppColors.primary))
      .animate(onPlay: (controller) => controller.repeat(reverse: true))
      .fadeIn(duration: 360.ms)
      .scaleXY(
          begin: .84, end: 1.05, duration: 1800.ms, curve: Curves.easeInOut)
      .then()
      .scaleXY(
          begin: 1.05, end: .94, duration: 1800.ms, curve: Curves.easeInOut);
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.retry});
  final String message;
  final Future<void> Function() retry;

  @override
  Widget build(BuildContext context) => GlassCard(
        borderRadius: 18,
        enableBlur: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: AppColors.expense.withOpacity(.12),
        border: Border.all(color: AppColors.expense.withOpacity(.28)),
        child: Row(children: [
          Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.expense.withOpacity(.14)),
                  child: const Icon(Icons.cloud_off_rounded,
                      size: 18, color: AppColors.expense))
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scaleXY(begin: .94, end: 1.06, duration: 1100.ms),
          const SizedBox(width: 11),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Sync needs attention',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(message,
                    style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant))
              ])),
          TextButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'))
        ]),
      );
}

class _HoverLift extends StatefulWidget {
  const _HoverLift({required this.child, this.lift = 5});
  final Widget child;
  final double lift;

  @override
  State<_HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<_HoverLift> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          duration: 180.ms,
          curve: Curves.easeOutCubic,
          scale: _hovered ? 1.008 : 1,
          child: AnimatedSlide(
              duration: 180.ms,
              curve: Curves.easeOutCubic,
              offset: Offset(0, _hovered ? -.008 : 0),
              child: AnimatedContainer(
                  duration: 180.ms,
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                      boxShadow: _hovered
                          ? [
                              BoxShadow(
                                  color:
                                      AppColors.primary.withOpacity(.15),
                                  blurRadius: 26,
                                  offset: Offset(0, widget.lift))
                            ]
                          : const []),
                  child: widget.child)),
        ),
      );
}

class _PressableButton extends StatelessWidget {
  const _PressableButton(
      {required this.label, required this.icon, required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = AppColors.ctaBg(isDark);
    final fg = AppColors.ctaFg(isDark);

    return BouncyTap(
      enableHaptic: true,
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.ctaBorder(isDark)),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : const Color(0xFF0F172A))
                  .withOpacity(isDark ? 0.45 : 0.20),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BouncyTap(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.65),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.16)
                : Colors.black.withOpacity(0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: theme.colorScheme.onSurface),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon(
      {required this.icon, required this.tooltip, required this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => BouncyTap(
        onTap: onPressed,
        scaleDown: 0.88,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.1),
          ),
          child: Icon(icon, size: 18),
        ),
      );
}

class _BroLedgerCard extends StatelessWidget {
  const _BroLedgerCard({required this.expenses});
  final List<ExpenseModel> expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);

    final broExpenses = expenses.where((e) {
      final name = e.categoryName.toLowerCase();
      final title = e.title.toLowerCase();
      return name.contains('bro') ||
          name.contains('vro') ||
          name.contains('friend') ||
          name.contains('lent') ||
          name.contains('lend') ||
          name.contains('due') ||
          title.contains('bro') ||
          title.contains('vro') ||
          title.contains('friend') ||
          title.contains('lent');
    }).toList();

    final totalLent = broExpenses.fold(0.0, (sum, e) => sum + e.amount);

    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Text('👥', style: TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bro Ledger • Money Lent to Friends',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Never forget money given to bros',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _GhostButton(
                label: '+ Lend Money',
                icon: Icons.add_rounded,
                onPressed: () => AddEditExpenseModal.show(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Lent to Bros',
                          style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(
                        formatINR(totalLent),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: totalLent > 0 ? AppColors.cyan : accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bro Entries Logged',
                          style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(
                        '${broExpenses.length} entries',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

const _colors = [
  AppColors.primary,
  AppColors.pink,
  AppColors.cyan,
  AppColors.amber,
  AppColors.income
];
