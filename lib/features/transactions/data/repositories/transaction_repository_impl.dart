import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  static const String _boxName = 'user_transactions_box';

  @override
  Future<List<TransactionEntity>> getTransactions(String userEmail) async {
    final box = await Hive.openBox(_boxName);
    final key = "${userEmail}_transactions";
    final data = box.get(key);
    if (data == null) return [];

    final list = jsonDecode(data as String) as List;
    return list.map((item) {
      final map = Map<String, dynamic>.from(item);
      return TransactionEntity(
        id: map['id'] as String,
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
        paymentMethod: map['paymentMethod'] as String,
        description: map['description'] as String,
        type: map['type'] as String,
      );
    }).toList()..sort((a, b) => b.date.compareTo(a.date)); // Newest first
  }

  @override
  Future<void> saveTransaction(
    String userEmail,
    TransactionEntity transaction,
  ) async {
    final box = await Hive.openBox(_boxName);
    final key = "${userEmail}_transactions";
    final list = await getTransactions(userEmail);

    final index = list.indexWhere((tx) => tx.id == transaction.id);
    if (index >= 0) {
      list[index] = transaction;
    } else {
      list.add(transaction);
    }

    final serialized = list
        .map(
          (tx) => {
            'id': tx.id,
            'amount': tx.amount,
            'category': tx.category,
            'date': tx.date.toIso8601String(),
            'paymentMethod': tx.paymentMethod,
            'description': tx.description,
            'type': tx.type,
          },
        )
        .toList();

    await box.put(key, jsonEncode(serialized));
  }

  @override
  Future<void> deleteTransaction(String userEmail, String id) async {
    final box = await Hive.openBox(_boxName);
    final key = "${userEmail}_transactions";
    final list = await getTransactions(userEmail);

    list.removeWhere((tx) => tx.id == id);

    final serialized = list
        .map(
          (tx) => {
            'id': tx.id,
            'amount': tx.amount,
            'category': tx.category,
            'date': tx.date.toIso8601String(),
            'paymentMethod': tx.paymentMethod,
            'description': tx.description,
            'type': tx.type,
          },
        )
        .toList();

    await box.put(key, jsonEncode(serialized));
  }
}
