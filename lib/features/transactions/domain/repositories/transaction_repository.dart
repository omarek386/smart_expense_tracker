import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<List<TransactionEntity>> getTransactions(String userEmail);
  Future<void> saveTransaction(String userEmail, TransactionEntity transaction);
  Future<void> deleteTransaction(String userEmail, String id);
}
