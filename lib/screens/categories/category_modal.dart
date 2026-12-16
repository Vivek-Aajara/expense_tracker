import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/category.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/paisio_card.dart';

class CategoryModal extends StatefulWidget {
  const CategoryModal({super.key});

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CategoryModal(),
    );
  }

  @override
  State<CategoryModal> createState() => _CategoryModalState();
}

class _CategoryModalState extends State<CategoryModal> {
  final _controller = TextEditingController();
  String _selectedEmoji = '🏷️';

  static const List<String> _emojis = [
    '🍔',
    '🛒',
    '🚗',
    '⚡',
    '🛍️',
    '🎬',
    '🏥',
    '🎓',
    '✈️',
    '🏋️',
    '☕',
    '💼',
    '💻',
    '🎁',
    '🏠',
    '🍿',
    '📱',
    '💳',
    '🏖️',
    '🐕',
    '🍕',
    '💡',
    '💰',
    '🚀',
    '🍷',
    '🚲',
    '🎮',
    '🏦',
    '🪙',
    '🎟️',
  ];

  static const List<String> _presets = [
    '🛒 Groceries',
    '🍔 Dining Out',
    '🚗 Transport',
    '⚡ Utilities',
    '🛍️ Shopping',
    '🎬 Entertainment',
    '🏥 Health',
    '💼 Salary',
    '☕ Coffee',
    '✈️ Travel',
    '🎓 Education',
    '🏋️ Fitness',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addCategory(String name, {String? emoji}) async {
    final cleanName = CategoryEmojiHelper.getCleanName(name);
    if (cleanName.trim().isEmpty) return;

    final emojiPrefix = emoji ?? _selectedEmoji;
    final fullName = '$emojiPrefix $cleanName';

    final categoryProvider = context.read<CategoryProvider>();
    HapticFeedback.lightImpact();
    await categoryProvider.addCategory(fullName);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    final categoryProvider = context.watch<CategoryProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.88;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: PaisioCard(
            borderRadius: 28,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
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
                  const SizedBox(height: 14),

                  // Header Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              '🏷️',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Categories',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Add or edit a category',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Emoji Selection Scroll Strip
                  Text(
                    'Pick an Emoji:',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 46,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _emojis.length,
                      itemBuilder: (ctx, idx) {
                        final em = _emojis[idx];
                        final isSelected = _selectedEmoji == em;

                        return BouncyTap(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedEmoji = em);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.only(right: 8),
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? accent.withValues(alpha: 0.2)
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.06)
                                      : Colors.black.withValues(alpha: 0.04)),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? accent
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.black.withValues(alpha: 0.08)),
                                width: isSelected ? 1.8 : 1.0,
                              ),
                            ),
                            child: Text(
                              em,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Inline Category Name Field + Add Button
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          _selectedEmoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Category name (e.g. Travel)...',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                          ),
                          onSubmitted: (val) => _addCategory(val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BouncyTap(
                        onTap: () => _addCategory(_controller.text),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.add_rounded,
                                  size: 18, color: theme.colorScheme.onPrimary),
                              const SizedBox(width: 4),
                              Text(
                                'Add',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Preset Suggestion Chips
                  Text(
                    'Quick Preset Emojis:',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presets.map((preset) {
                      final clean = CategoryEmojiHelper.getCleanName(preset);
                      final emoji = CategoryEmojiHelper.getEmoji(preset);
                      final exists = categoryProvider.categories.any((c) =>
                          CategoryEmojiHelper.getCleanName(c.name)
                              .toLowerCase() ==
                          clean.toLowerCase());

                      return BouncyTap(
                        onTap: exists
                            ? null
                            : () => _addCategory(clean, emoji: emoji),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: exists
                                ? AppColors.income.withValues(alpha: 0.14)
                                : (isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.white),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: exists
                                  ? AppColors.income.withValues(alpha: 0.4)
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.12)
                                      : Colors.black.withValues(alpha: 0.1)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(emoji, style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 6),
                              Text(
                                clean,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: exists
                                      ? AppColors.income
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                              if (exists) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.check_circle_rounded,
                                    size: 14, color: AppColors.income),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Active Categories Header
                  Text(
                    'Active Categories (${categoryProvider.categories.length}):',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Active Categories List
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: categoryProvider.categories.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'No custom categories yet. Pick an emoji and enter a name above!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const BouncingScrollPhysics(),
                            itemCount: categoryProvider.categories.length,
                            itemBuilder: (ctx, idx) {
                              final cat = categoryProvider.categories[idx];
                              final emoji =
                                  CategoryEmojiHelper.getEmoji(cat.name);
                              final cleanName =
                                  CategoryEmojiHelper.getCleanName(cat.name);
                              final appCat = Categories.byName(cat.name);

                              final count = expenseProvider.expenses
                                  .where((e) =>
                                      e.categoryId == cat.id ||
                                      e.categoryName == cat.name)
                                  .length;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.04)
                                      : Colors.black.withValues(alpha: 0.03),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.06),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: appCat.color.withValues(
                                                alpha: isDark ? 0.2 : 0.12),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: appCat.color
                                                  .withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: Text(
                                            emoji,
                                            style:
                                                const TextStyle(fontSize: 18),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          cleanName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color:
                                                accent.withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '$count items',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: accent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        IconButton(
                                          icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: AppColors.rose),
                                          onPressed: () {
                                            HapticFeedback.lightImpact();
                                            categoryProvider
                                                .deleteCategory(cat.id);
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 18),

                  // Modal Actions (Cancel & Done)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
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
                        child: SizedBox(
                          height: 48,
                          child: FilledButton(
                            onPressed: () => Navigator.pop(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: theme.colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Done',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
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
