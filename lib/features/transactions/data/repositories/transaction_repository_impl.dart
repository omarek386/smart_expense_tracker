import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Resolves the Firebase UID corresponding to the given email address.
  Future<String> _getUserId(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser != null && currentUser.email?.toLowerCase() == email.toLowerCase()) {
      return currentUser.uid;
    }

    // Lookup corresponding user doc
    final query = await _firestore
        .collection('users')
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.id;
    }

    // Fallback to a path-safe sanitized email key if profile does not exist yet
    return email.replaceAll(RegExp(r'[.@#$\[\]]'), '_');
  }

  @override
  Future<List<TransactionEntity>> getTransactions(String userEmail) async {
    final uid = await _getUserId(userEmail);
    
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return TransactionEntity(
        id: doc.id,
        amount: (data['amount'] as num).toDouble(),
        category: data['category'] as String? ?? "Other",
        date: (data['date'] as Timestamp).toDate(),
        paymentMethod: data['paymentMethod'] as String? ?? "Cash",
        description: data['description'] as String? ?? "",
        type: data['type'] as String? ?? "expense",
      );
    }).toList()..sort((a, b) => b.date.compareTo(a.date)); // Newest first
  }

  @override
  Stream<List<TransactionEntity>> getTransactionsStream(String userEmail) async* {
    final uid = await _getUserId(userEmail);
    yield* _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return TransactionEntity(
          id: doc.id,
          amount: (data['amount'] as num).toDouble(),
          category: data['category'] as String? ?? "Other",
          date: (data['date'] as Timestamp).toDate(),
          paymentMethod: data['paymentMethod'] as String? ?? "Cash",
          description: data['description'] as String? ?? "",
          type: data['type'] as String? ?? "expense",
        );
      }).toList()..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  @override
  Future<void> saveTransaction(String userEmail, TransactionEntity transaction) async {
    final uid = await _getUserId(userEmail);
    
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .doc(transaction.id)
        .set({
          'amount': transaction.amount,
          'category': transaction.category,
          'date': Timestamp.fromDate(transaction.date),
          'paymentMethod': transaction.paymentMethod,
          'description': transaction.description,
          'type': transaction.type,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  @override
  Future<void> deleteTransaction(String userEmail, String id) async {
    final uid = await _getUserId(userEmail);
    
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .doc(id)
        .delete();
  }
}
