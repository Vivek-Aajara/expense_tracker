import 'package:expense_tracker/core/theme/material.dart';

class AppCategory {
  final String name;
  final String emoji;
  final IconData icon;
  final Color color;
  final bool isIncome;

  const AppCategory(
    this.name,
    this.icon,
    this.color, {
    this.emoji = '🏷️',
    this.isIncome = false,
  });
}

class CategoryEmojiHelper {
  static final RegExp _emojiRegex = RegExp(
    r'(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])',
  );

  static String getEmoji(String categoryName) {
    final match = _emojiRegex.firstMatch(categoryName);
    if (match != null) {
      return match.group(0)!;
    }

    final lower = categoryName.toLowerCase();
    if (lower.contains('bro') || lower.contains('vro') || lower.contains('friend') || lower.contains('lent') || lower.contains('lend') || lower.contains('brother') || lower.contains('due') || lower.contains('borrow')) return '👥';
    if (lower.contains('grocery') || lower.contains('market') || lower.contains('supermarket')) return '🛒';
    if (lower.contains('food') || lower.contains('din') || lower.contains('restaurant') || lower.contains('eat') || lower.contains('burger')) return '🍔';
    if (lower.contains('transport') || lower.contains('car') || lower.contains('cab') || lower.contains('fuel') || lower.contains('bus') || lower.contains('taxi')) return '🚗';
    if (lower.contains('bill') || lower.contains('util') || lower.contains('electric') || lower.contains('light') || lower.contains('power')) return '⚡';
    if (lower.contains('shop') || lower.contains('cloth') || lower.contains('store') || lower.contains('buy')) return '🛍️';
    if (lower.contains('health') || lower.contains('med') || lower.contains('doctor') || lower.contains('pharmacy')) return '🏥';
    if (lower.contains('mov') || lower.contains('entertain') || lower.contains('film') || lower.contains('cinema') || lower.contains('game')) return '🎬';
    if (lower.contains('sal') || lower.contains('income') || lower.contains('pay') || lower.contains('job') || lower.contains('work')) return '💼';
    if (lower.contains('coffee') || lower.contains('tea') || lower.contains('cafe') || lower.contains('starbucks')) return '☕';
    if (lower.contains('gift') || lower.contains('reward') || lower.contains('present')) return '🎁';
    if (lower.contains('rent') || lower.contains('house') || lower.contains('home') || lower.contains('stay')) return '🏠';
    if (lower.contains('edu') || lower.contains('school') || lower.contains('book') || lower.contains('course')) return '🎓';
    if (lower.contains('fit') || lower.contains('gym') || lower.contains('sport') || lower.contains('workout')) return '🏋️';
    if (lower.contains('crypto') || lower.contains('invest') || lower.contains('stock') || lower.contains('share')) return '🪙';
    if (lower.contains('pet') || lower.contains('dog') || lower.contains('cat') || lower.contains('vet')) return '🐕';
    if (lower.contains('sub') || lower.contains('stream') || lower.contains('netflix') || lower.contains('spotify')) return '📱';
    if (lower.contains('travel') || lower.contains('flight') || lower.contains('trip') || lower.contains('tour') || lower.contains('hotel')) return '✈️';
    if (lower.contains('freelance') || lower.contains('gig') || lower.contains('side')) return '💻';
    if (lower.contains('sav') || lower.contains('bank') || lower.contains('deposit')) return '🏦';
    return '🏷️';
  }

  static String getCleanName(String categoryName) {
    final regex = RegExp(
      r'^(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])+\s*',
    );
    final cleaned = categoryName.replaceFirst(regex, '').trim();
    return cleaned.isEmpty ? categoryName : cleaned;
  }
}

class Categories {
  static const List<AppCategory> expense = [
    AppCategory('Bro Money / Lent to Friends', Icons.people_rounded, Color(0xFF0284C7), emoji: '👥'),
    AppCategory('Food & Dining', Icons.restaurant_rounded, Color(0xFFF97316), emoji: '🍔'),
    AppCategory('Groceries', Icons.shopping_cart_rounded, Color(0xFF10B981), emoji: '🛒'),
    AppCategory('Transport', Icons.directions_car_rounded, Color(0xFF0284C7), emoji: '🚗'),
    AppCategory('Bills & Utilities', Icons.bolt_rounded, Color(0xFFF59E0B), emoji: '⚡'),
    AppCategory('Shopping', Icons.shopping_bag_rounded, Color(0xFFEC4899), emoji: '🛍️'),
    AppCategory('Entertainment', Icons.movie_rounded, Color(0xFF8B5CF6), emoji: '🎬'),
    AppCategory('Health & Care', Icons.favorite_rounded, Color(0xFFE11D48), emoji: '🏥'),
    AppCategory('Education', Icons.school_rounded, Color(0xFF6366F1), emoji: '🎓'),
    AppCategory('Travel & Tours', Icons.flight_takeoff_rounded, Color(0xFF06B6D4), emoji: '✈️'),
    AppCategory('Fitness & Gym', Icons.fitness_center_rounded, Color(0xFF84CC16), emoji: '🏋️'),
    AppCategory('Coffee & Cafe', Icons.local_cafe_rounded, Color(0xFFD97706), emoji: '☕'),
    AppCategory('Other Expense', Icons.category_rounded, Color(0xFF64748B), emoji: '🏷️'),
  ];

  static const List<AppCategory> income = [
    AppCategory('Salary & Pay', Icons.payments_rounded, Color(0xFF10B981), emoji: '💼', isIncome: true),
    AppCategory('Freelance', Icons.laptop_mac_rounded, Color(0xFF14B8A6), emoji: '💻', isIncome: true),
    AppCategory('Gifts & Rewards', Icons.card_giftcard_rounded, Color(0xFFF59E0B), emoji: '🎁', isIncome: true),
    AppCategory('Investments', Icons.trending_up_rounded, Color(0xFF06B6D4), emoji: '📈', isIncome: true),
    AppCategory('Savings', Icons.savings_rounded, Color(0xFF3B82F6), emoji: '🏦', isIncome: true),
    AppCategory('Other Income', Icons.account_balance_wallet_rounded, Color(0xFF10B981), emoji: '💰', isIncome: true),
  ];

  static AppCategory byName(String name) {
    final clean = CategoryEmojiHelper.getCleanName(name);
    return [...expense, ...income].firstWhere(
      (c) => c.name.toLowerCase() == clean.toLowerCase() || c.name.toLowerCase().contains(clean.toLowerCase()),
      orElse: () => AppCategory(
        clean.isEmpty ? 'General' : clean,
        Icons.category_rounded,
        const Color(0xFF0284C7),
        emoji: CategoryEmojiHelper.getEmoji(name),
      ),
    );
  }
}
