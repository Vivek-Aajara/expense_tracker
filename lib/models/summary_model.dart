class CategorySummary {
  final String category;
  final String transactionType;
  final double total;
  final int count;

  const CategorySummary({
    required this.category,
    this.transactionType = 'expense',
    required this.total,
    required this.count,
  });

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      category: (json['category'] as String?) ?? 'Uncategorized',
      transactionType: (json['transaction_type'] as String?) ?? 'expense',
      total: double.tryParse((json['total'] ?? '0').toString()) ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'category': category,
        'transaction_type': transactionType,
        'total': total.toStringAsFixed(2),
        'count': count,
      };
}

class DailySummary {
  final String date;
  final String transactionType;
  final double total;

  const DailySummary({
    required this.date,
    required this.transactionType,
    required this.total,
  });

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      date: (json['date'] as String?) ?? '',
      transactionType: (json['transaction_type'] as String?) ?? 'expense',
      total: double.tryParse((json['total'] ?? '0').toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'transaction_type': transactionType,
        'total': total.toStringAsFixed(2),
      };
}

class MonthlyTrendSummary {
  final String month;
  final String transactionType;
  final double total;

  const MonthlyTrendSummary({
    required this.month,
    required this.transactionType,
    required this.total,
  });

  factory MonthlyTrendSummary.fromJson(Map<String, dynamic> json) {
    return MonthlyTrendSummary(
      month: (json['month'] as String?) ?? '',
      transactionType: (json['transaction_type'] as String?) ?? 'expense',
      total: double.tryParse((json['total'] ?? '0').toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'month': month,
        'transaction_type': transactionType,
        'total': total.toStringAsFixed(2),
      };
}

class ExpenseSummaryModel {
  final String month;
  final double total;
  final double incomeTotal;
  final double expenseTotal;
  final double balance;
  final int count;
  final List<CategorySummary> byCategory;
  final List<DailySummary> daily;
  final List<MonthlyTrendSummary> monthlyTrend;

  const ExpenseSummaryModel({
    required this.month,
    required this.total,
    this.incomeTotal = 0.0,
    this.expenseTotal = 0.0,
    this.balance = 0.0,
    required this.count,
    required this.byCategory,
    this.daily = const [],
    this.monthlyTrend = const [],
  });

  factory ExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    final catList = <CategorySummary>[];
    if (json['by_category'] != null && json['by_category'] is List) {
      for (final item in json['by_category'] as List) {
        if (item is Map<String, dynamic>) {
          catList.add(CategorySummary.fromJson(item));
        }
      }
    }

    final dailyList = <DailySummary>[];
    if (json['daily'] != null && json['daily'] is List) {
      for (final item in json['daily'] as List) {
        if (item is Map<String, dynamic>) {
          dailyList.add(DailySummary.fromJson(item));
        }
      }
    }

    final trendList = <MonthlyTrendSummary>[];
    if (json['monthly_trend'] != null && json['monthly_trend'] is List) {
      for (final item in json['monthly_trend'] as List) {
        if (item is Map<String, dynamic>) {
          trendList.add(MonthlyTrendSummary.fromJson(item));
        }
      }
    }

    final expTotal = double.tryParse(
            (json['expense_total'] ?? json['total'] ?? '0').toString()) ??
        0.0;
    final incTotal =
        double.tryParse((json['income_total'] ?? '0').toString()) ?? 0.0;
    final bal = json['balance'] != null
        ? (double.tryParse(json['balance'].toString()) ?? (incTotal - expTotal))
        : (incTotal - expTotal);

    return ExpenseSummaryModel(
      month: (json['month'] as String?) ?? '',
      total: expTotal,
      incomeTotal: incTotal,
      expenseTotal: expTotal,
      balance: bal,
      count: (json['count'] as num?)?.toInt() ?? 0,
      byCategory: catList,
      daily: dailyList,
      monthlyTrend: trendList,
    );
  }

  Map<String, dynamic> toJson() => {
        'month': month,
        'total': total.toStringAsFixed(2),
        'income_total': incomeTotal.toStringAsFixed(2),
        'expense_total': expenseTotal.toStringAsFixed(2),
        'balance': balance.toStringAsFixed(2),
        'count': count,
        'by_category': byCategory.map((item) => item.toJson()).toList(),
        'daily': daily.map((item) => item.toJson()).toList(),
        'monthly_trend': monthlyTrend.map((item) => item.toJson()).toList(),
      };
}
