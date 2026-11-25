class CategorySummary {
  final String category;
  final double total;
  final int count;

  const CategorySummary({
    required this.category,
    required this.total,
    required this.count,
  });

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      category: (json['category'] as String?) ?? 'Uncategorized',
      total: double.tryParse((json['total'] ?? '0').toString()) ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class ExpenseSummaryModel {
  final String month;
  final double total;
  final int count;
  final List<CategorySummary> byCategory;

  const ExpenseSummaryModel({
    required this.month,
    required this.total,
    required this.count,
    required this.byCategory,
  });

  factory ExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    final list = <CategorySummary>[];
    if (json['by_category'] != null && json['by_category'] is List) {
      for (final item in json['by_category'] as List) {
        if (item is Map<String, dynamic>) {
          list.add(CategorySummary.fromJson(item));
        }
      }
    }

    return ExpenseSummaryModel(
      month: (json['month'] as String?) ?? '',
      total: double.tryParse((json['total'] ?? '0').toString()) ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      byCategory: list,
    );
  }
}
