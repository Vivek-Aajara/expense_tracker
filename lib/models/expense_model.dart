class ExpenseModel {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final int categoryId;
  final String categoryName;
  final String note;
  final String transactionType;

  const ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.categoryName,
    this.note = '',
    this.transactionType = 'expense',
  });

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        'amount': amount.toStringAsFixed(2),
        'date':
            '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'category': categoryId,
        'note': note,
        'transaction_type': transactionType,
      };

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    var catId = 1;
    var catName = 'General';

    if (json['category'] != null) {
      if (json['category'] is Map) {
        final catMap = json['category'] as Map<String, dynamic>;
        catId = (catMap['id'] as num?)?.toInt() ?? 1;
        catName = (catMap['name'] as String?) ?? 'General';
      } else if (json['category'] is num) {
        catId = (json['category'] as num).toInt();
        catName = (json['category_name'] as String?) ?? 'Category #$catId';
      } else if (json['category'] is String) {
        catName = json['category'] as String;
      }
    }

    if (json['category_name'] != null && json['category_name'] is String) {
      catName = json['category_name'] as String;
    }

    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['date'] as String);
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return ExpenseModel(
      id: (json['id'] as num?)?.toInt(),
      title: (json['title'] as String?) ?? 'Untitled',
      amount: double.tryParse((json['amount'] ?? '0').toString()) ?? 0.0,
      date: parsedDate,
      categoryId: catId,
      categoryName: catName,
      note: (json['note'] as String?) ?? '',
      transactionType: (json['transaction_type'] as String?) ?? 'expense',
    );
  }

  ExpenseModel copyWith({
    int? id,
    String? title,
    double? amount,
    DateTime? date,
    int? categoryId,
    String? categoryName,
    String? note,
    String? transactionType,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      note: note ?? this.note,
      transactionType: transactionType ?? this.transactionType,
    );
  }
}
