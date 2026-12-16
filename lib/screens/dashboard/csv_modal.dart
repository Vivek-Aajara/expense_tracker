import 'package:csv/csv.dart';
import 'package:expense_tracker/core/theme/material.dart';
import 'package:provider/provider.dart';

import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/csv_exporter.dart';
import '../../widgets/paisio_card.dart';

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

      if (availableCategories.isEmpty) {
        setState(() {
          _statusMessage = 'Add a category before importing transactions.';
          _isSuccess = false;
          _isImporting = false;
        });
        return;
      }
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
        if (row.length >= 5 &&
            (row[0] is int || int.tryParse(row[0].toString()) != null)) {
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
          orElse: () => availableCategories.first,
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
      if (!mounted) return;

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
      if (!mounted) return;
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
    return SafeArea(
      top: false,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: PaisioCard(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text('CSV files',
                            style: theme.textTheme.titleLarge)),
                    const CloseButton(),
                  ]),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.ios_share_rounded,
                        color: theme.colorScheme.primary),
                    title: const Text('Export CSV'),
                    subtitle: const Text('Share the current list'),
                    onTap: _isImporting ? null : _handleExport,
                  ),
                  const Divider(height: 24),
                  Text('Import transactions',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(
                      'Paste one row per transaction. Use your existing category names.'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _csvController,
                    enabled: !_isImporting,
                    minLines: 4,
                    maxLines: 8,
                    autocorrect: false,
                    style: theme.textTheme.bodySmall,
                    decoration: const InputDecoration(
                      hintText: 'Title,Amount,Category,Date,Type',
                      hintMaxLines: 3,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _isImporting
                          ? null
                          : () => setState(() {
                                _csvController.text = _sampleCsv;
                                _statusMessage = null;
                              }),
                      child: const Text('Use sample rows'),
                    ),
                  ),
                  if (_statusMessage != null) ...[
                    Text(_statusMessage!,
                        style: TextStyle(
                            color: _isSuccess
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error)),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: _isImporting ? null : _handleImport,
                    child: _isImporting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Import rows'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
