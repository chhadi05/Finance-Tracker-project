enum TransactionType { income, expense }

extension TransactionTypeX on TransactionType {
  String get label => this == TransactionType.income ? 'Income' : 'Expense';
  bool get isIncome => this == TransactionType.income;
}

/// A single income or expense entry.
class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final TransactionType type;
  final String? note;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.type,
    this.note,
  });

  bool get isIncome => type == TransactionType.income;

  /// Amount with sign: positive for income, negative for expense.
  double get signedAmount => isIncome ? amount : -amount;

  TransactionModel copyWith({
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    TransactionType? type,
    String? note,
  }) {
    return TransactionModel(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      type: type ?? this.type,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'type': type.name,
        'note': note,
      };

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      type: TransactionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      note: json['note'] as String?,
    );
  }

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
