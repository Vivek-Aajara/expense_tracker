import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/category_model.dart';
import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/paisio_picker.dart';
import '../categories/category_modal.dart';

class AddEditExpenseModal extends StatefulWidget {
  final ExpenseModel? existing;

  const AddEditExpenseModal({super.key, this.existing});

  static Future<void> show(BuildContext context,
      {ExpenseModel? existing}) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditExpenseModal(existing: existing),
    );
  }

  @override
  State<AddEditExpenseModal> createState() => _AddEditExpenseModalState();
}

class _AddEditExpenseModalState extends State<AddEditExpenseModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;

  late DateTime _selectedDate;
  int? _selectedCategoryId;
  late String _transactionType;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _transactionType = e?.transactionType ?? 'expense';
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _amountCtrl = TextEditingController(
      text: e != null
          ? (e.amount == e.amount.roundToDouble()
              ? e.amount.toStringAsFixed(0)
              : e.amount.toString())
          : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _selectedDate = e?.date ?? DateTime.now();
    _selectedCategoryId = e?.categoryId;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String name) {
    switch (name.toLowerCase()) {
      case 'groceries':
        return AppColors.income;
      case 'transport':
        return AppColors.cyan;
      case 'utilities':
        return AppColors.amber;
      case 'shopping':
        return AppColors.teal;
      case 'health':
        return AppColors.expense;
      case 'salary':
        return AppColors.income;
      default:
        return const Color(0xFFF97316);
    }
  }

  IconData _getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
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
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Future<void> _pickCategory(List<CategoryModel> categories) async {
    FocusScope.of(context).unfocus();
    final picked = await PaisioPickerSheet.show<int>(
      context: context,
      title: 'Select Category',
      subtitle: 'Organise this entry into a budget group',
      selectedValue: _selectedCategoryId,
      trailingAction: TextButton.icon(
        onPressed: () async {
          Navigator.pop(context);
          await CategoryModal.show(context);
        },
        icon: const Icon(Icons.add_rounded, size: 16),
        label: const Text('New'),
      ),
      options: categories
          .map(
            (c) => PaisioPickerOption<int>(
              value: c.id,
              label: c.name,
              icon: _getCategoryIcon(c.name),
              color: _getCategoryColor(c.name),
            ),
          )
          .toList(),
    );
    if (picked != null && mounted) {
      setState(() => _selectedCategoryId = picked);
    }
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final categoryProvider = context.read<CategoryProvider>();
    final expenseProvider = context.read<ExpenseProvider>();

    final catId = _selectedCategoryId ??
        (categoryProvider.categories.isNotEmpty
            ? categoryProvider.categories.first.id
            : 1);

    final catName = categoryProvider.categories
        .firstWhere((c) => c.id == catId,
            orElse: () => CategoryModel(id: catId, name: 'General'))
        .name;

    final expense = ExpenseModel(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      amount: double.parse(_amountCtrl.text.trim()),
      date: _selectedDate,
      categoryId: catId,
      categoryName: catName,
      note: _noteCtrl.text.trim(),
      transactionType: _transactionType,
    );

    if (_isEditing) {
      await expenseProvider.updateExpense(expense);
    } else {
      await expenseProvider.addExpense(expense);
    }

    if (mounted) {
      HapticFeedback.mediumImpact();
      setState(() => _isSaving = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categoryProvider = context.watch<CategoryProvider>();
    final categories = categoryProvider.categories;

    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }

    final selectedCat = categories.isEmpty
        ? null
        : categories.firstWhere(
            (c) => c.id == _selectedCategoryId,
            orElse: () => categories.first,
          );

    final isExpense = _transactionType == 'expense';
    final accentColor = isExpense ? AppColors.expense : AppColors.income;
    final media = MediaQuery.of(context);
    final maxSheetHeight = media.size.height * 0.90;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: GlassCard(
            enableBlur: true,
            blurSigma: 16,
            borderRadius: 28,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            color: isDark
                ? const Color(0xFF0E1426).withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.94),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle Bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black26,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Title Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isEditing
                                  ? Icons.edit_note_rounded
                                  : Icons.add_card_rounded,
                              color: accentColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _isEditing
                                ? (isExpense ? 'Edit Expense' : 'Edit Income')
                                : (isExpense ? 'Add Expense' : 'Add Income'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Scrollable Form Body (resizes cleanly with mobile keyboard)
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Segmented Type Selector (Expense vs Income)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.black.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.09)
                                    : Colors.black.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(
                                          () => _transactionType = 'expense');
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      curve: Curves.easeOutCubic,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isExpense
                                            ? AppColors.expense
                                                .withValues(alpha: 0.16)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isExpense
                                              ? AppColors.expense
                                                  .withValues(alpha: 0.55)
                                              : Colors.transparent,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.arrow_downward_rounded,
                                            size: 16,
                                            color: isExpense
                                                ? AppColors.expenseLight
                                                : AppColors.mutedText,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Expense',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: isExpense
                                                  ? (isDark
                                                      ? const Color(0xFFFB7185)
                                                      : AppColors.expense)
                                                  : AppColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(
                                          () => _transactionType = 'income');
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      curve: Curves.easeOutCubic,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                        color: !isExpense
                                            ? AppColors.income
                                                .withValues(alpha: 0.16)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: !isExpense
                                              ? AppColors.income
                                                  .withValues(alpha: 0.55)
                                              : Colors.transparent,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.arrow_upward_rounded,
                                            size: 16,
                                            color: !isExpense
                                                ? AppColors.income
                                                : AppColors.mutedText,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Income',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: !isExpense
                                                  ? AppColors.income
                                                  : AppColors.mutedText,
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
                          const SizedBox(height: 14),

                          // Amount Field (Clean INR Symbol, No Label Clipping)
                          _FieldLabel(
                            text: isExpense
                                ? 'Expense Amount (\u20B9)'
                                : 'Income Amount (\u20B9)',
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _amountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}')),
                            ],
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                            ),
                            decoration: InputDecoration(
                              prefixText: '\u20B9 ',
                              prefixStyle: theme.textTheme.headlineSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: accentColor),
                              hintText: '0.00',
                              prefixIcon: Icon(
                                isExpense
                                    ? Icons.remove_circle_outline_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: accentColor,
                              ),
                            ),
                            validator: (val) {
                              final num = double.tryParse((val ?? '').trim());
                              if (num == null || num <= 0) {
                                return 'Enter a valid amount';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          // Title Field
                          _FieldLabel(
                            text: isExpense
                                ? 'Title / Description'
                                : 'Income Source',
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _titleCtrl,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: isExpense
                                  ? 'e.g. Grocery Restock, Fuel, Electric Bill'
                                  : 'e.g. Salary, Client Invoice, Dividend',
                              prefixIcon:
                                  const Icon(Icons.description_outlined),
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Enter a title'
                                    : null,
                          ),
                          const SizedBox(height: 14),

                          // Custom Category Picker Field + Quick Create Button
                          const _FieldLabel(text: 'Category'),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: PaisioSelectField(
                                  valueText: selectedCat?.name ?? 'Select Category',
                                  icon: _getCategoryIcon(
                                      selectedCat?.name ?? 'General'),
                                  iconColor: _getCategoryColor(
                                      selectedCat?.name ?? 'General'),
                                  dotColor: selectedCat != null
                                      ? _getCategoryColor(selectedCat.name)
                                      : null,
                                  onTap: () => _pickCategory(categories),
                                ),
                              ),
                              const SizedBox(width: 8),
                              BouncyTap(
                                enableHaptic: true,
                                onTap: () => CategoryModal.show(context),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.14)
                                          : Colors.black
                                              .withValues(alpha: 0.10),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: AppColors.accent(isDark),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Date Picker Field
                          const _FieldLabel(text: 'Date'),
                          const SizedBox(height: 6),
                          PaisioSelectField(
                            valueText: DateFormat('EEE, d MMMM yyyy')
                                .format(_selectedDate),
                            icon: Icons.calendar_today_rounded,
                            iconColor: AppColors.cyan,
                            onTap: _pickDate,
                          ),
                          const SizedBox(height: 14),

                          // Optional Note Field
                          const _FieldLabel(text: 'Note / Memo (Optional)'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _noteCtrl,
                            maxLines: 2,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Add additional details...',
                              prefixIcon: Icon(Icons.notes_rounded),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons: Cancel and Save (Crisp white contrast)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 50,
                          child: FilledButton(
                            onPressed: _isSaving ? null : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isEditing
                                        ? 'Save Changes'
                                        : (isExpense
                                            ? 'Save Expense'
                                            : 'Save Income'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: Colors.white,
                                    ),
                                  ),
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
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
