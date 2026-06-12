class TransactionEntity {
  final String id;
  final double amount;
  final String category;
  final DateTime date;
  final String paymentMethod;
  final String description;
  final String type; // 'income' or 'expense'

  TransactionEntity({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.paymentMethod,
    required this.description,
    required this.type,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  TransactionEntity copyWith({
    String? id,
    double? amount,
    String? category,
    DateTime? date,
    String? paymentMethod,
    String? description,
    String? type,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      type: type ?? this.type,
    );
  }
}
