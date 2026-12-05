import 'package:expense_tracker/models/summary_model.dart';
import 'package:expense_tracker/screens/analytics/analytics_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Analytics Pie Chart Percentage Math Tests', () {
    test('Percentages across categories sum to exactly 100%', () {
      final categories = [
        const CategorySummary(category: 'Groceries', total: 100.0, count: 2),
        const CategorySummary(category: 'Transport', total: 100.0, count: 1),
        const CategorySummary(category: 'Utilities', total: 100.0, count: 1),
      ];

      final pcts = _AnalyticsScreenState.computeExactPercentages(categories);
      final sum = pcts.values.fold(0, (a, b) => a + b);

      expect(sum, equals(100));
      expect(pcts['Groceries'], equals(34)); // 33.33% rounded up
      expect(pcts['Transport'], equals(33)); // 33.33%
      expect(pcts['Utilities'], equals(33)); // 33.33%
    });

    test('Percentages with unequal distributions sum to exactly 100%', () {
      final categories = [
        const CategorySummary(category: 'Groceries', total: 450.0, count: 5),
        const CategorySummary(category: 'Transport', total: 250.0, count: 3),
        const CategorySummary(category: 'Utilities', total: 150.0, count: 2),
        const CategorySummary(category: 'Dining Out', total: 150.0, count: 2),
      ];

      final pcts = _AnalyticsScreenState.computeExactPercentages(categories);
      final sum = pcts.values.fold(0, (a, b) => a + b);

      expect(sum, equals(100));
      expect(pcts['Groceries'], equals(45));
      expect(pcts['Transport'], equals(25));
      expect(pcts['Utilities'], equals(15));
      expect(pcts['Dining Out'], equals(15));
    });

    test('Empty categories list returns empty map', () {
      final pcts = _AnalyticsScreenState.computeExactPercentages([]);
      expect(pcts, isEmpty);
    });
  });
}
