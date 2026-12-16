import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/category_model.dart';
import '../../models/expense_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/paisio_card.dart';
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
      options: categories.map((c) {
        final emoji = CategoryEmojiHelper.getEmoji(c.name);
        final clean = CategoryEmojiHelper.getCleanName(c.name);
        final appCat = Categories.byName(c.name);

        return PaisioPickerOption<int>(
          value: c.id,
          label: clean,
          emoji: emoji,
          color: appCat.color,
        );
      }).toList(),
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

    final selectedEmoji = selectedCat != null
        ? CategoryEmojiHelper.getEmoji(selectedCat.name)
        : '🏷️';
    final selectedCleanName = selectedCat != null
        ? CategoryEmojiHelper.getCleanName(selectedCat.name)
        : 'Select Category';
    final selectedAppCat =
        selectedCat != null ? Categories.byName(selectedCat.name) : null;

    final isExpense = _transactionType == 'expense';
    final accentColor = theme.colorScheme.primary;
    final media = MediaQuery.of(context);
    final maxSheetHeight = media.size.height * 0.90;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: PaisioCard(
            borderRadius: 28,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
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

                  Row(children: [
                    Expanded(
                        child: Text(
                      _isEditing ? 'Edit transaction' : 'New transaction',
                      style: theme.textTheme.titleLarge,
                    )),
                    const CloseButton(),
                  ]),
                  const SizedBox(height: 10),
                  // Scrollable Form Body
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment(
                                    value: 'expense',
                                    label: FittedBox(child: Text('Expense'))),
                                ButtonSegment(
                                    value: 'income',
                                    label: FittedBox(child: Text('Income'))),
                              ],
                              selected: {_transactionType},
                              onSelectionChanged: (selected) {
                                HapticFeedback.selectionClick();
                                setState(
                                    () => _transactionType = selected.single);
                              },
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Amount Field
                          const _FieldLabel(text: 'Amount'),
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
                                ? 'What did you pay for?'
                                : 'Where did it come from?',
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _titleCtrl,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: isExpense
                                  ? 'Sunday market'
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

                          // Emoji Category Picker Field + Quick Create Category Button
                          const _FieldLabel(text: 'Category'),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: PaisioSelectField(
                                  valueText:
                                      '$selectedEmoji  $selectedCleanName',
                                  icon: selectedAppCat?.icon ??
                                      Icons.category_rounded,
                                  iconColor: selectedAppCat?.color ??
                                      theme.colorScheme.primary,
                                  dotColor: selectedAppCat?.color,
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
                                    color: theme.colorScheme.primary,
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
                            iconColor: theme.colorScheme.primary,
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

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_isEditing
                              ? 'Save changes'
                              : (isExpense ? 'Save expense' : 'Save income')),
                    ),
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
