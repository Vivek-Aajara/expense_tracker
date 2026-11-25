enum TxType { expense, income }

class TransactionModel {
  final int? id;
  final String title;
  final double amount;
  final TxType type;
  final String category;
  final DateTime date;
  final String note;

  const TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  bool get isIncome => type == TxType.income;

  TransactionModel copyWith({
    int? id,
    String? title,
    double? amount,
    TxType? type,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'category': category,
        'date': date.millisecondsSinceEpoch,
        'note': note,
      };

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TxType.values.byName(map['type'] as String),
      category: map['category'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: (map['note'] as String?) ?? '',
    );
  }
}
