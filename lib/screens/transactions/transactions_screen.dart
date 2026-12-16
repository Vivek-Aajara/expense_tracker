import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/category.dart';
import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/ambient_circle_background.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/paisio_picker.dart';
import '../expenses/add_edit_expense_modal.dart';

class TransactionsScreen extends StatefulWidget {
  final bool standalone;

  const TransactionsScreen({super.key, this.standalone = false});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedTypeFilter = 'all'; // 'all', 'expense', 'income'

  final List<String> _presetFilters = [
    'All Month',
    'Last 7 Days',
    'High Spend (> ₹1,000)',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String categoryName, String transactionType) {
    if (transactionType == 'income') return AppColors.income;
    switch (categoryName.toLowerCase()) {
      case 'groceries':
        return AppColors.emerald;
      case 'transport':
        return AppColors.cyan;
      case 'utilities':
        return AppColors.amber;
      case 'shopping':
        return AppColors.teal;
      case 'health':
        return AppColors.rose;
      case 'salary':
      case 'freelance':
      case 'investment':
        return AppColors.income;
      case 'dining out':
      default:
        return const Color(0xFFF97316);
    }
  }

  IconData _getCategoryIcon(String categoryName, String transactionType) {
    if (transactionType == 'income') return Icons.account_balance_wallet_rounded;
    switch (categoryName.toLowerCase()) {
      case 'groceries':
        return Icons.shopping_cart_rounded;
      case 'transport':
        return Icons.directions_car_rounded;
      case 'utilities':
        return Icons.lightbulb_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'health':
        return Icons.health_and_safety_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'salary':
      case 'freelance':
        return Icons.account_balance_wallet_rounded;
      case 'dining out':
      default:
        return Icons.restaurant_rounded;
    }
  }

  String _orderingLabel(String ordering) {
    switch (ordering) {
      case 'date':
        return 'Oldest First';
      case '-amount':
        return 'Highest Spend';
      case 'amount':
        return 'Lowest Spend';
      case '-date':
      default:
        return 'Newest First';
    }
  }

  Future<void> _openCategoryFilter(
    BuildContext context,
    ExpenseProvider expenseProvider,
    CategoryProvider categoryProvider,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    const allValue = -1;

    final options = <PaisioPickerOption<int>>[
      PaisioPickerOption<int>(
        value: allValue,
        label: 'All Categories',
        subtitle: 'Show every category',
        icon: Icons.layers_rounded,
        color: accent,
      ),
      ...categoryProvider.categories.map(
        (c) {
          final emoji = CategoryEmojiHelper.getEmoji(c.name);
          final clean = CategoryEmojiHelper.getCleanName(c.name);
          return PaisioPickerOption<int>(
            value: c.id,
            label: clean,
            emoji: emoji,
            color: _getCategoryColor(c.name, 'expense'),
          );
        },
      ),
    ];

    final picked = await PaisioPickerSheet.show<int>(
      context: context,
      title: 'Filter by Category',
      subtitle: 'Choose a category to narrow your transaction stream',
      options: options,
      selectedValue: expenseProvider.selectedCategoryId ?? allValue,
    );

    if (picked != null) {
      expenseProvider.setCategoryFilter(picked == allValue ? null : picked);
    }
  }

  Future<void> _openOrderingFilter(
    BuildContext context,
    ExpenseProvider expenseProvider,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);

    final picked = await PaisioPickerSheet.show<String>(
      context: context,
      title: 'Sort Transactions',
      subtitle: 'Order entries by date or amount',
      selectedValue: expenseProvider.ordering,
      options: [
        PaisioPickerOption(
          value: '-date',
          label: 'Newest First',
          subtitle: 'Most recent activity on top',
          icon: Icons.schedule_rounded,
          color: accent,
        ),
        PaisioPickerOption(
          value: 'date',
          label: 'Oldest First',
          subtitle: 'Earliest entries first',
          icon: Icons.history_rounded,
          color: AppColors.teal,
        ),
        const PaisioPickerOption(
          value: '-amount',
          label: 'Highest Spend',
          subtitle: 'Largest amounts at the top',
          icon: Icons.trending_up_rounded,
          color: AppColors.rose,
        ),
        const PaisioPickerOption(
          value: 'amount',
          label: 'Lowest Spend',
          subtitle: 'Smallest amounts first',
          icon: Icons.trending_down_rounded,
          color: AppColors.income,
        ),
      ],
    );

    if (picked != null) {
      expenseProvider.setOrdering(picked);
    }
  }

  Future<void> _confirmDelete(ExpenseModel expense) async {
    final expenseProvider = context.read<ExpenseProvider>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(expense.transactionType == 'income' ? 'Delete Income?' : 'Delete Expense?'),
        content: Text('Are you sure you want to delete "${expense.title}"?'),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && expense.id != null) {
      await expenseProvider.deleteExpense(expense.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final baseList = expenseProvider.filteredExpenses;
    final filteredList = baseList.where((e) {
      if (_selectedTypeFilter == 'expense') return e.transactionType != 'income';
      if (_selectedTypeFilter == 'income') return e.transactionType == 'income';
      return true;
    }).toList();

    final filteredIncomeSum = filteredList
        .where((e) => e.transactionType == 'income')
        .fold(0.0, (sum, e) => sum + e.amount);

    final filteredExpenseSum = filteredList
        .where((e) => e.transactionType != 'income')
        .fold(0.0, (sum, e) => sum + e.amount);

    final selectedCatName = expenseProvider.selectedCategoryId == null
        ? 'All Categories'
        : categoryProvider.categories
            .where((c) => c.id == expenseProvider.selectedCategoryId)
            .map((c) => c.name)
            .firstOrNull ??
            'All Categories';

    final bodyContent = SafeArea(
      bottom: widget.standalone,
      child: Column(
        children: [
          // Filter Bar Container
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Column(
              children: [
                // Segmented Transaction Type Selector (All vs Expenses vs Income)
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
                            setState(() => _selectedTypeFilter = 'all');
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedTypeFilter == 'all'
                                  ? AppColors.ctaBg(isDark)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'All Activity',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: _selectedTypeFilter == 'all'
                                    ? AppColors.ctaFg(isDark)
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedTypeFilter = 'expense');
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedTypeFilter == 'expense'
                                  ? AppColors.expense.withValues(alpha: 0.16)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _selectedTypeFilter == 'expense'
                                    ? AppColors.expense.withValues(alpha: 0.50)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.arrow_downward_rounded,
                                    size: 14, color: AppColors.expense),
                                const SizedBox(width: 4),
                                Text(
                                  'Expenses',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: _selectedTypeFilter == 'expense'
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
                            setState(() => _selectedTypeFilter = 'income');
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedTypeFilter == 'income'
                                  ? AppColors.income.withValues(alpha: 0.16)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _selectedTypeFilter == 'income'
                                    ? AppColors.income.withValues(alpha: 0.50)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.arrow_upward_rounded,
                                    size: 14, color: AppColors.income),
                                const SizedBox(width: 4),
                                Text(
                                  'Income',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: _selectedTypeFilter == 'income'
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
                const SizedBox(height: 10),

                // Instant Search Input
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search by title, category or note...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              expenseProvider.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) => expenseProvider.setSearchQuery(val),
                ),
                const SizedBox(height: 10),

                // Quick Preset Pills
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _presetFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final preset = _presetFilters[i];
                      final selected = expenseProvider.selectedPreset == preset;
                      return BouncyTap(
                        enableHaptic: true,
                        scaleDown: 0.96,
                        onTap: () => expenseProvider.setPresetFilter(preset),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.ctaBg(isDark)
                                : (isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.white.withValues(alpha: 0.72)),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected
                                  ? Colors.transparent
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.12)
                                      : Colors.black.withValues(alpha: 0.08)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (selected) ...[
                                Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: AppColors.ctaFg(isDark),
                                ),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                preset,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: selected
                                      ? AppColors.ctaFg(isDark)
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Category & Ordering Selectors
                Row(
                  children: [
                    Expanded(
                      child: PaisioSelectField(
                        compact: true,
                        valueText: selectedCatName,
                        icon: Icons.layers_rounded,
                        iconColor: expenseProvider.selectedCategoryId == null
                            ? accent
                            : _getCategoryColor(selectedCatName, 'expense'),
                        dotColor: expenseProvider.selectedCategoryId == null
                            ? null
                            : _getCategoryColor(selectedCatName, 'expense'),
                        onTap: () => _openCategoryFilter(
                            context, expenseProvider, categoryProvider),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PaisioSelectField(
                        compact: true,
                        valueText: _orderingLabel(expenseProvider.ordering),
                        icon: Icons.swap_vert_rounded,
                        iconColor: accent,
                        onTap: () =>
                            _openOrderingFilter(context, expenseProvider),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Enhanced Count & Summary Breakdown Card
                GlassCard(
                  borderRadius: 16,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${filteredList.length} ${filteredList.length == 1 ? 'entry' : 'entries'}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (_selectedTypeFilter != 'expense' && filteredIncomeSum > 0) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.income.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '+${formatCompactINR(filteredIncomeSum)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.income,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (_selectedTypeFilter != 'income' && filteredExpenseSum > 0) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.expense.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '-${formatCompactINR(filteredExpenseSum)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.expense,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 120fps Animated List Stream
          Expanded(
            child: filteredList.isEmpty
                ? Padding(
                    padding: EdgeInsets.only(
                        bottom: widget.standalone ? 40 : 100),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.black.withValues(alpha: 0.04),
                            ),
                            child: Icon(
                              Icons.receipt_long_outlined,
                              size: 34,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No transactions match your query.',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics()),
                    padding: EdgeInsets.fromLTRB(
                        16, 8, 16, widget.standalone ? 96 : 168),
                    itemCount: filteredList.length,
                    itemBuilder: (ctx, idx) {
                      final e = filteredList[idx];
                      final isIncome = e.transactionType == 'income';
                      final catColor = _getCategoryColor(e.categoryName, e.transactionType);
                      final catIcon = _getCategoryIcon(e.categoryName, e.transactionType);

                      final card = RepaintBoundary(
                        child: Dismissible(
                          key: ValueKey('expense-${e.id ?? idx}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: AppColors.rose,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete_forever_rounded,
                                color: Colors.white, size: 26),
                          ),
                          confirmDismiss: (_) async {
                            await _confirmDelete(e);
                            return false;
                          },
                          child: GlassCard(
                            borderRadius: 22,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            onTap: () => AddEditExpenseModal.show(context,
                                existing: e),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: catColor.withValues(alpha: isIncome ? 0.18 : 0.14),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: catColor.withValues(alpha: isIncome ? 0.40 : 0.28),
                                    ),
                                  ),
                                  child:
                                      Icon(catIcon, color: catColor, size: 20),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: catColor.withValues(
                                                  alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              isIncome ? 'Income • ${e.categoryName}' : e.categoryName,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color: catColor,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            DateFormat('d MMM').format(e.date),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${isIncome ? '+' : '-'}${formatINR(e.amount)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        color: isIncome
                                            ? AppColors.income
                                            : AppColors.expense,
                                      ),
                                    ),
                                    if (e.note.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        e.note,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );

                      if (idx < 8) {
                        return card
                            .animate()
                            .fadeIn(duration: 240.ms, delay: (idx * 24).ms)
                            .slideY(
                                begin: 0.06,
                                end: 0.0,
                                curve: Curves.easeOutCubic);
                      }
                      return card;
                    },
                  ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Activity & Transactions',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded, size: 20),
            tooltip: 'Export CSV Report',
            onPressed: () {
              HapticFeedback.selectionClick();
              CsvExporter.exportAndShareExpenses(
                viewSize: MediaQuery.sizeOf(context),
                expenses: filteredList,
                month: expenseProvider.selectedMonth,
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: widget.standalone
          ? AmbientCircleBackground(child: bodyContent)
          : bodyContent,
      floatingActionButton: BouncyTap(
        enableHaptic: true,
        onTap: () => AddEditExpenseModal.show(context),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.ctaBg(isDark),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.ctaBorder(isDark)),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : const Color(0xFF0F172A))
                    .withValues(alpha: isDark ? 0.45 : 0.20),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded,
                  size: 20, color: AppColors.ctaFg(isDark)),
              const SizedBox(width: 6),
              Text(
                'Add Transaction',
                style: TextStyle(
                  color: AppColors.ctaFg(isDark),
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
