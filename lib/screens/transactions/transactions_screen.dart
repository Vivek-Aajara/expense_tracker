import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/category.dart';
import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/paisio_card.dart';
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

  static const List<String> _presetFilters = [
    'All Month',
    'Last 7 Days',
    'Over ₹1,000',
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

  String _orderingLabel(String ordering) {
    switch (ordering) {
      case 'date':
        return 'Oldest First';
      case '-amount':
        return 'Highest amount';
      case 'amount':
        return 'Lowest amount';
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
    final accent = Theme.of(context).colorScheme.primary;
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
      subtitle: 'Show transactions in one category',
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
    final accent = Theme.of(context).colorScheme.primary;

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
        const PaisioPickerOption(
          value: 'date',
          label: 'Oldest First',
          subtitle: 'Earliest entries first',
          icon: Icons.history_rounded,
          color: AppColors.teal,
        ),
        const PaisioPickerOption(
          value: '-amount',
          label: 'Highest amount',
          subtitle: 'Largest amounts at the top',
          icon: Icons.trending_up_rounded,
          color: AppColors.rose,
        ),
        const PaisioPickerOption(
          value: 'amount',
          label: 'Lowest amount',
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
        title: Text(expense.transactionType == 'income'
            ? 'Delete Income?'
            : 'Delete Expense?'),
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
    final colors = theme.colorScheme;
    final accent = theme.colorScheme.primary;
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final baseList = expenseProvider.filteredExpenses;
    final filteredList = baseList.where((e) {
      if (expenseProvider.selectedPreset == 'Over ₹1,000' && e.amount <= 1000) {
        return false;
      }
      if (_selectedTypeFilter == 'expense') {
        return e.transactionType != 'income';
      }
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: 'Export filtered CSV',
            onPressed: filteredList.isEmpty
                ? null
                : () {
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
      floatingActionButton:
          widget.standalone || MediaQuery.sizeOf(context).width >= 900
              ? FloatingActionButton.extended(
                  onPressed: () => AddEditExpenseModal.show(context),
                  label: const Text('Add transaction'),
                  icon: const Icon(Icons.add))
              : null,
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: RefreshIndicator(
          onRefresh: expenseProvider.fetchData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search transactions',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchCtrl.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  expenseProvider.setSearchQuery('');
                                },
                              ),
                      ),
                      onChanged: expenseProvider.setSearchQuery,
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 'all', label: Text('All')),
                        ButtonSegment(
                            value: 'expense',
                            label: FittedBox(child: Text('Expenses'))),
                        ButtonSegment(
                            value: 'income',
                            label: FittedBox(child: Text('Income'))),
                      ],
                      selected: {_selectedTypeFilter},
                      onSelectionChanged: (value) =>
                          setState(() => _selectedTypeFilter = value.first),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        for (final preset in _presetFilters)
                          Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(preset),
                                selected:
                                    preset == expenseProvider.selectedPreset,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    expenseProvider.setPresetFilter(preset),
                              )),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                          child: PaisioSelectField(
                        compact: true,
                        valueText: selectedCatName,
                        icon: Icons.layers_rounded,
                        iconColor: accent,
                        onTap: () => _openCategoryFilter(
                            context, expenseProvider, categoryProvider),
                      )),
                      const SizedBox(width: 10),
                      Expanded(
                          child: PaisioSelectField(
                        compact: true,
                        valueText: _orderingLabel(expenseProvider.ordering),
                        icon: Icons.swap_vert_rounded,
                        iconColor: accent,
                        onTap: () =>
                            _openOrderingFilter(context, expenseProvider),
                      )),
                    ]),
                    const SizedBox(height: 18),
                    Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                              "${filteredList.length} ${filteredList.length == 1 ? 'entry' : 'entries'} · ${DateFormat('MMM yyyy').format(expenseProvider.selectedMonth)}",
                              style: theme.textTheme.labelLarge),
                          Text(
                              [
                                if (filteredIncomeSum > 0)
                                  '+${formatCompactINR(filteredIncomeSum)}',
                                if (filteredExpenseSum > 0)
                                  '−${formatCompactINR(filteredExpenseSum)}',
                              ].join('   '),
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: colors.primary)),
                        ]),
                    const SizedBox(height: 12),
                    if (expenseProvider.isLoading)
                      const LinearProgressIndicator(),
                    if (filteredList.isEmpty && !expenseProvider.isLoading)
                      const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('No matching transactions',
                              textAlign: TextAlign.center)),
                  ],
                )),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                sliver: SliverList.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (ctx, index) {
                      final e = filteredList[index];
                      final income = e.transactionType == 'income';
                      return Dismissible(
                        key: ValueKey('expense-${e.id ?? index}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                              color: colors.error,
                              borderRadius: BorderRadius.circular(16)),
                          child:
                              Icon(Icons.delete_outline, color: colors.onError),
                        ),
                        confirmDismiss: (_) async {
                          await _confirmDelete(e);
                          return false;
                        },
                        child: PaisioCard(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 15),
                          onTap: () =>
                              AddEditExpenseModal.show(context, existing: e),
                          child: Row(children: [
                            CircleAvatar(
                                radius: 18,
                                backgroundColor: colors.surfaceContainerLow,
                                child: Icon(
                                    Categories.byName(e.categoryName).icon,
                                    size: 19,
                                    color: accent)),
                            const SizedBox(width: 12),
                            Expanded(
                                flex: 3,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(e.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall),
                                      const SizedBox(height: 4),
                                      Text(
                                          "${CategoryEmojiHelper.getCleanName(e.categoryName)} · ${DateFormat('d MMM').format(e.date)}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall),
                                      if (e.note.isNotEmpty)
                                        Text(e.note,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                    color: colors
                                                        .onSurfaceVariant)),
                                    ])),
                            const SizedBox(width: 8),
                            Expanded(
                                flex: 2,
                                child: FittedBox(
                                    alignment: Alignment.centerRight,
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      "${income ? '+' : '−'}${formatINR(e.amount)}",
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                              color: income
                                                  ? colors.primary
                                                  : colors.onSurface),
                                    ))),
                          ]),
                        ),
                      );
                    }),
              ),
            ],
          ),
        ),
      ))),
    );
  }
}
