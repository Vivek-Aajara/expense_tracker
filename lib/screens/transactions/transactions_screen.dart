import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/ambient_circle_background.dart';
import '../../widgets/glass_card.dart';
import '../expenses/add_edit_expense_modal.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchCtrl = TextEditingController();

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

  IconData _getCategoryIcon(String categoryName) {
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
      case 'dining out':
      default:
        return Icons.restaurant_rounded;
    }
  }

  Future<void> _confirmDelete(ExpenseModel expense) async {
    final expenseProvider = context.read<ExpenseProvider>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: Text('Are you sure you want to delete "${expense.title}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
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
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final filteredList = expenseProvider.filteredExpenses;
    final totalSum = expenseProvider.filteredTotalSum;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Interactive Expense Stream',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Export CSV Report',
            onPressed: () {
              CsvExporter.exportAndShareExpenses(
                expenses: filteredList,
                month: expenseProvider.selectedMonth,
              );
            },
          ),
        ],
      ),
      body: AmbientCircleBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Filter Bar Container
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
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
                    const SizedBox(height: 12),

                    // Quick Preset Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _presetFilters.map((preset) {
                          final selected =
                              expenseProvider.selectedPreset == preset;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(preset),
                              selected: selected,
                              selectedColor: AppColors.emerald.withOpacity(0.2),
                              onSelected: (_) =>
                                  expenseProvider.setPresetFilter(preset),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Category & Ordering Selectors
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int?>(
                            value: expenseProvider.selectedCategoryId,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              hintText: 'All Categories',
                            ),
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('All Categories'),
                              ),
                              ...categoryProvider.categories.map((c) {
                                return DropdownMenuItem<int?>(
                                  value: c.id,
                                  child: Text(c.name),
                                );
                              }),
                            ],
                            onChanged: (val) =>
                                expenseProvider.setCategoryFilter(val),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: expenseProvider.ordering,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: '-date', child: Text('Newest First')),
                              DropdownMenuItem(
                                  value: 'date', child: Text('Oldest First')),
                              DropdownMenuItem(
                                  value: '-amount',
                                  child: Text('Highest Spend')),
                              DropdownMenuItem(
                                  value: 'amount', child: Text('Lowest Spend')),
                            ],
                            onChanged: (val) {
                              if (val != null) expenseProvider.setOrdering(val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Total Count & Filtered Sum Badge
                    GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${filteredList.length} expenses found',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Total: ${formatINR(totalSum)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Staggered Animated List Stream
              Expanded(
                child: filteredList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withOpacity(0.4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No transactions match your query.',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: filteredList.length,
                        itemBuilder: (ctx, idx) {
                          final e = filteredList[idx];
                          final catColor = _getCategoryColor(e.categoryName);
                          final catIcon = _getCategoryIcon(e.categoryName);

                          return Dismissible(
                            key: ValueKey('expense-${e.id ?? idx}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: AppColors.rose,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete_forever_rounded,
                                  color: Colors.white, size: 28),
                            ),
                            confirmDismiss: (_) async {
                              await _confirmDelete(e);
                              return false;
                            },
                            child: GlassCard(
                              borderRadius: 24,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              onTap: () => AddEditExpenseModal.show(context,
                                  existing: e),
                              child: Row(
                                children: [
                                  // Category Icon Avatar
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: catColor.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: catColor.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Icon(catIcon,
                                        color: catColor, size: 20),
                                  ),
                                  const SizedBox(width: 14),

                                  // Details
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
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color:
                                                    catColor.withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                e.categoryName,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: catColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              DateFormat('d MMM')
                                                  .format(e.date),
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),

                                  // Amount
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${e.transactionType == 'income' ? '+' : '-'}${formatINR(e.amount)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          color: e.transactionType == 'income'
                                              ? AppColors.emerald
                                              : AppColors.rose,
                                        ),
                                      ),
                                      if (e.note.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          e.note,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 300.ms, delay: (idx * 35).ms)
                                .slideY(begin: 0.1, end: 0.0),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddEditExpenseModal.show(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Expense'),
      ),
    );
  }
}
