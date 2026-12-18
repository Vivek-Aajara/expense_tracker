import 'package:expense_tracker/core/theme/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/expense_model.dart';
import '../../models/summary_model.dart';
import '../../providers/expense_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/flowing_circles.dart';
import '../../widgets/paiso_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../budget/budget_modal.dart';
import '../expenses/add_edit_expense_modal.dart';
import '../transactions/transactions_screen.dart';
import 'csv_modal.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onViewAll;
  const DashboardScreen({super.key, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<ExpenseProvider>();
    final month = data.selectedMonth;
    final summary = data.summary;
    final spent = summary?.expenseTotal ?? 0.0;
    final income = summary?.incomeTotal ?? 0.0;
    final categories = (summary?.byCategory ?? const <CategorySummary>[])
        .where((c) => c.transactionType != 'income' && c.total > 0)
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    final items = [...data.expenses]..sort((a, b) => b.date.compareTo(a.date));
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final now = DateTime.now();
    final days = month.year == now.year && month.month == now.month
        ? now.day
        : DateUtils.getDaysInMonth(month.year, month.month);
    final colors = Theme.of(context).colorScheme;
    final recent = _Recent(
        items: items.take(5).toList(),
        onViewAll: onViewAll ??
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const TransactionsScreen(standalone: true))));
    final spending =
        _Spending(categories: categories, spent: spent, daily: spent / days);

    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const FlowingCircles(),
        SafeArea(
          child: RefreshIndicator(
            onRefresh: data.fetchData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding:
                  EdgeInsets.fromLTRB(wide ? 32 : 16, 12, wide ? 32 : 16, 32),
              child: Center(
                  child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        if (wide)
                          Text('Overview',
                              style: Theme.of(context).textTheme.headlineSmall)
                        else
                          const Flexible(
                              child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: PaisoLogo(size: 32))),
                        const Spacer(),
                        IconButton(
                            tooltip: 'Import or export CSV',
                            icon: const Icon(Icons.import_export_rounded),
                            onPressed: () => CsvModal.show(context)),
                        const SunMoonToggle(),
                        if (wide) ...[
                          const SizedBox(width: 12),
                          FilledButton.icon(
                              onPressed: () =>
                                  AddEditExpenseModal.show(context),
                              icon: const Icon(Icons.add),
                              label: const Text('Add transaction')),
                        ],
                      ]),
                      const SizedBox(height: 8),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                                tooltip: 'Previous month',
                                icon: const Icon(Icons.chevron_left),
                                onPressed: () => data.changeMonth(-1)),
                            Flexible(
                                child: Text(
                                    DateFormat('MMMM yyyy').format(month),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium)),
                            IconButton(
                                tooltip: 'Next month',
                                icon: const Icon(Icons.chevron_right),
                                onPressed: () => data.changeMonth(1)),
                          ]),
                      if (data.errorMessage != null || data.isOffline)
                        Row(children: [
                          Icon(Icons.cloud_off_outlined,
                              color: colors.onSurfaceVariant),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(data.errorMessage ??
                                  'Offline · Showing saved data')),
                          TextButton(
                              onPressed: data.fetchData,
                              child: const Text('Retry')),
                        ]),
                      const SizedBox(height: 8),
                      if (data.isLoading)
                        const LinearProgressIndicator(minHeight: 2),
                      _Balance(
                          income: income,
                          spent: spent,
                          balance: summary?.balance ?? income - spent),
                      const SizedBox(height: 14),
                      _Budget(limit: data.monthlyBudget, spent: spent),
                      const SizedBox(height: 14),
                      LayoutBuilder(builder: (context, box) {
                        if (box.maxWidth < 730) {
                          return Column(children: [
                            recent,
                            const SizedBox(height: 24),
                            spending
                          ]);
                        }
                        return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: recent),
                              const SizedBox(width: 24),
                              Expanded(flex: 5, child: spending),
                            ]);
                      }),
                    ]),
              )),
            ),
          ),
        )
      ]),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance(
      {required this.income, required this.spent, required this.balance});
  final double income, spent, balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = colors.onPrimaryContainer;
    final fill = colors.primaryContainer;
    final trim = colors.tertiaryContainer;
    Widget flow(String label, double value, IconData icon) => Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, color: trim, size: 17),
              const SizedBox(width: 5),
              Flexible(
                  child:
                      Text(label, style: TextStyle(color: trim, fontSize: 13))),
            ]),
            const SizedBox(height: 5),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(formatINR(value),
                    style: theme.textTheme.titleLarge
                        ?.copyWith(color: ink, fontSize: 20))),
          ]),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: fill.withValues(alpha: .18),
              blurRadius: 20,
              offset: const Offset(0, 8))
        ],
      ),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                      colors: [
                    Color.lerp(fill, Colors.black, .33)!,
                    fill,
                    Color.lerp(fill, trim, .11)!
                  ],
                      stops: const [
                    0,
                    .61,
                    1
                  ])),
              child: Stack(children: [
                const Positioned.fill(child: FlowingCircles(engraving: true)),
                Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly balance',
                            style: theme.textTheme.labelLarge
                                ?.copyWith(color: trim, letterSpacing: .45)),
                        const SizedBox(height: 6),
                        FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(formatINR(balance),
                                style: theme.textTheme.displaySmall?.copyWith(
                                    color: ink,
                                    fontSize: 42,
                                    letterSpacing: -1.6,
                                    fontWeight: FontWeight.w600))),
                        const SizedBox(height: 20),
                        Divider(color: ink.withValues(alpha: .25), height: 1),
                        const SizedBox(height: 16),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              flow('Income', income, Icons.south_west_rounded),
                              const SizedBox(width: 14),
                              flow('Spent', spent, Icons.north_east_rounded),
                            ]),
                      ],
                    )),
              ]))),
    );
  }
}

class _Budget extends StatelessWidget {
  const _Budget({required this.limit, required this.spent});
  final double limit, spent;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final left = limit - spent;
    return PaisoCard(
      onTap: () => BudgetModal.show(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(limit > 0 ? 'Monthly budget' : 'Set a monthly budget',
                  style: theme.textTheme.titleMedium)),
          if (limit > 0) ...[
            Text('${(spent / limit * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(
                    color: left < 0 ? colors.error : colors.primary,
                    fontWeight: FontWeight.w700)),
            const SizedBox(width: 10),
          ],
          Icon(Icons.edit_outlined,
              size: 18, color: colors.primary, semanticLabel: 'Edit budget'),
        ]),
        if (limit > 0) ...[
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: (spent / limit).clamp(0.0, 1.0),
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
            color: left < 0 ? colors.error : colors.primary,
            backgroundColor: colors.surfaceContainerLow,
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 4, children: [
            Text('${formatINR(left.abs())} ${left < 0 ? 'over' : 'left'}',
                style: theme.textTheme.titleSmall?.copyWith(
                    color: left < 0 ? colors.error : colors.primary)),
            Text('of ${formatINR(limit)}',
                style: TextStyle(color: colors.onSurfaceVariant)),
          ]),
        ],
      ]),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent({required this.items, required this.onViewAll});
  final List<ExpenseModel> items;
  final VoidCallback onViewAll;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(
            child: Text('Recent activity', style: theme.textTheme.titleMedium)),
        TextButton(onPressed: onViewAll, child: const Text('View all')),
      ]),
      PaisoCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: items.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(children: [
                  Text('No transactions here yet.',
                      style: theme.textTheme.bodyMedium),
                  TextButton.icon(
                      onPressed: () => AddEditExpenseModal.show(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add a transaction')),
                ]))
            : Column(children: [
                for (final item in items) ...[
                  if (item != items.first) const Divider(height: 1, indent: 48),
                  InkWell(
                    onTap: () =>
                        AddEditExpenseModal.show(context, existing: item),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(children: [
                        CircleAvatar(
                            radius: 18,
                            backgroundColor: colors.surfaceContainerLow,
                            child: Icon(
                                Categories.byName(item.categoryName).icon,
                                color: colors.primary,
                                size: 19)),
                        const SizedBox(width: 12),
                        Expanded(
                            flex: 3,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall),
                                  const SizedBox(height: 3),
                                  Text(
                                      '${CategoryEmojiHelper.getCleanName(item.categoryName)} · ${DateFormat('d MMM').format(item.date)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                              color: colors.onSurfaceVariant)),
                                ])),
                        const SizedBox(width: 8),
                        Expanded(
                            flex: 2,
                            child: FittedBox(
                                alignment: Alignment.centerRight,
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${item.transactionType == 'income' ? '+' : '−'}${formatINR(item.amount)}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                      color: item.transactionType == 'income'
                                          ? (theme.brightness == Brightness.dark
                                              ? const Color(0xff6de6ac)
                                              : const Color(0xff076943))
                                          : colors.onSurface),
                                ))),
                      ]),
                    ),
                  ),
                ],
              ]),
      ),
    ]);
  }
}

class _Spending extends StatelessWidget {
  const _Spending(
      {required this.categories, required this.spent, required this.daily});
  final List<CategorySummary> categories;
  final double spent, daily;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
          height: 48,
          child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Spending by category',
                  style: theme.textTheme.titleMedium))),
      PaisoCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (categories.isEmpty)
          const Text('Add an expense to see where your money went.'),
        for (final c in categories) ...[
          Row(children: [
            Expanded(
                child: Text(CategoryEmojiHelper.getCleanName(c.category),
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Expanded(
                child: FittedBox(
                    alignment: Alignment.centerRight,
                    fit: BoxFit.scaleDown,
                    child: Text(formatINR(c.total),
                        style: theme.textTheme.titleSmall))),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: spent > 0 ? (c.total / spent).clamp(0.0, 1.0) : 0,
            minHeight: 6,
            color: colors.primary,
            backgroundColor: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 16),
        ],
        if (categories.isNotEmpty)
          Text('${formatINR(daily)} per day on average',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant)),
      ])),
    ]);
  }
}
