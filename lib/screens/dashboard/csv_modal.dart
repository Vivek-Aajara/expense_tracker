import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/glass_card.dart';

class CsvModal extends StatefulWidget {
  const CsvModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CsvModal(),
    );
  }

  @override
  State<CsvModal> createState() => _CsvModalState();
}

class _CsvModalState extends State<CsvModal> {
  final _csvController = TextEditingController();
  bool _isImporting = false;
  String? _statusMessage;
  bool _isSuccess = false;

  static const _sampleCsv = '''Title,Amount,Category,Date,Type
Groceries,1250,Food,2026-11-20,expense
Freelance Project,15000,Salary,2026-11-15,income
Metro Pass,800,Transport,2026-11-12,expense
Coffee with Team,350,Food,2026-11-18,expense''';

  @override
  void dispose() {
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _handleExport() async {
    final expenses = context.read<ExpenseProvider>();
    final viewSize = MediaQuery.sizeOf(context);
    Navigator.pop(context);
    await CsvExporter.exportAndShareExpenses(
      viewSize: viewSize,
      expenses: expenses.expenses,
      month: expenses.selectedMonth,
    );
  }

  Future<void> _handleImport() async {
    final rawText = _csvController.text.trim();
    if (rawText.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter or paste CSV rows to import.';
        _isSuccess = false;
      });
      return;
    }

    setState(() {
      _isImporting = true;
      _statusMessage = null;
    });

    try {
      final categoryProvider = context.read<CategoryProvider>();
      final expenseProvider = context.read<ExpenseProvider>();
      final availableCategories = categoryProvider.categories;

      final defaultCatId =
          availableCategories.isNotEmpty ? availableCategories.first.id : 1;
      final defaultCatName = availableCategories.isNotEmpty
          ? availableCategories.first.name
          : 'General';

      final rows = csv.decode(rawText);

      if (rows.isEmpty) {
        setState(() {
          _statusMessage = 'No data found in provided CSV.';
          _isSuccess = false;
          _isImporting = false;
        });
        return;
      }

      // Check if row 0 is a header
      int startIndex = 0;
      final firstRow = rows.first;
      if (firstRow.isNotEmpty &&
          (firstRow[0].toString().toLowerCase().contains('title') ||
              firstRow[0].toString().toLowerCase().contains('id') ||
              firstRow[0].toString().toLowerCase().contains('name'))) {
        startIndex = 1;
      }

      int importedCount = 0;

      for (int i = startIndex; i < rows.length; i++) {
        final row = rows[i];
        if (row.isEmpty) continue;

        String title = 'Expense';
        double amount = 0.0;
        String catName = defaultCatName;
        int catId = defaultCatId;
        DateTime date = DateTime.now();
        String type = 'expense';

        // Support standard formats:
        // Format A: ID, Title, Amount, Category, Date, Note (from Export)
        // Format B: Title, Amount, Category, Date, Type
        if (row.length >= 5 && (row[0] is int || int.tryParse(row[0].toString()) != null)) {
          title = row[1].toString();
          amount = double.tryParse(row[2].toString()) ?? 0.0;
          catName = row[3].toString();
          date = DateTime.tryParse(row[4].toString()) ?? DateTime.now();
        } else if (row.length >= 2) {
          title = row[0].toString();
          amount = double.tryParse(row[1].toString()) ?? 0.0;
          if (row.length >= 3) catName = row[2].toString();
          if (row.length >= 4) {
            date = DateTime.tryParse(row[3].toString()) ?? DateTime.now();
          }
          if (row.length >= 5) {
            final t = row[4].toString().toLowerCase().trim();
            if (t == 'income' || t == 'expense') type = t;
          }
        }

        if (amount <= 0) continue;

        // Match category
        final matchedCat = availableCategories.firstWhere(
          (c) => c.name.toLowerCase() == catName.toLowerCase(),
          orElse: () => availableCategories.isNotEmpty
              ? availableCategories.first
              : availableCategories.first,
        );
        catId = matchedCat.id;
        catName = matchedCat.name;

        final newExpense = ExpenseModel(
          title: title,
          amount: amount,
          date: date,
          categoryId: catId,
          categoryName: catName,
          transactionType: type,
        );

        final success = await expenseProvider.addExpense(newExpense);
        if (success) importedCount++;
      }

      await expenseProvider.fetchData();

      setState(() {
        _isImporting = false;
        _isSuccess = importedCount > 0;
        _statusMessage = importedCount > 0
            ? 'Successfully imported $importedCount transaction${importedCount == 1 ? '' : 's'}!'
            : 'Could not import transactions. Check format and API status.';
      });

      if (importedCount > 0) {
        Future.delayed(const Duration(milliseconds: 1400), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      setState(() {
        _isImporting = false;
        _isSuccess = false;
        _statusMessage = 'Error parsing CSV: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: GlassCard(
            borderRadius: 28,
            padding: const EdgeInsets.all(24),
            color: isDark
                ? const Color(0xFF141932).withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.94),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.15),
                          ),
                          child: const Icon(
                            Icons.table_view_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CSV Import & Export',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Bulk load transactions or download backup',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Quick Action: Export CSV
                BouncyTap(
                  onTap: _handleExport,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.file_download_outlined,
                            color: AppColors.emerald, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Export Current Month CSV',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.emerald,
                                ),
                              ),
                              Text(
                                'Share or save file with all entries and category details',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.emerald, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Paste CSV Transactions',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _csvController.text = _sampleCsv,
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 14),
                      label: const Text('Try sample CSV',
                          style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                TextField(
                  controller: _csvController,
                  maxLines: 5,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Title,Amount,Category,Date,Type\n'
                        'Dinner,450,Food,2026-11-25,expense\n'
                        'Salary,50000,Salary,2026-11-01,income',
                    filled: true,
                    fillColor: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.03),
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: theme.dividerColor.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ),

                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: (_isSuccess ? AppColors.emerald : AppColors.expense)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            (_isSuccess ? AppColors.emerald : AppColors.expense)
                                .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isSuccess
                              ? Icons.check_circle_outline_rounded
                              : Icons.error_outline_rounded,
                          size: 16,
                          color: _isSuccess
                              ? AppColors.emerald
                              : AppColors.expense,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _statusMessage!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _isSuccess
                                  ? AppColors.emerald
                                  : AppColors.expense,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      enableHaptic: true,
                      onTap: _isImporting ? null : _handleImport,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.ctaBg(isDark),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.ctaBorder(isDark)),
                          boxShadow: [
                            BoxShadow(
                              color: (isDark
                                      ? Colors.black
                                      : const Color(0xFF0F172A))
                                  .withValues(alpha: isDark ? 0.45 : 0.18),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _isImporting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.ctaFg(isDark),
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.file_upload_outlined,
                                      size: 16, color: AppColors.ctaFg(isDark)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Import Rows',
                                    style: TextStyle(
                                      color: AppColors.ctaFg(isDark),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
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
          ),
        ),
      ),
    );
  }
}
