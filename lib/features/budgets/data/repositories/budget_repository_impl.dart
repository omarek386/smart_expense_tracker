import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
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
  Future<Map<String, double>> getBudgets(String userEmail) async {
    final uid = await _getUserId(userEmail);
    
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .doc('config')
        .get();

    if (!doc.exists) return {};

    final data = doc.data();
    if (data == null) return {};

    return data.map((k, v) => MapEntry(k, (v as num).toDouble()));
  }

  @override
  Stream<Map<String, double>> getBudgetsStream(String userEmail) async* {
    final uid = await _getUserId(userEmail);
    yield* _firestore
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .doc('config')
        .snapshots()
        .map((doc) {
      if (!doc.exists) return {};
      final data = doc.data();
      if (data == null) return {};
      return data.map((k, v) => MapEntry(k, (v as num).toDouble()));
    });
  }

  @override
  Future<void> saveBudget(String userEmail, String category, double limit) async {
    final uid = await _getUserId(userEmail);
    
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .doc('config')
        .set({
          category: limit,
        }, SetOptions(merge: true));
  }

  @override
  Future<void> saveGlobalBudget(String userEmail, double limit) async {
    await saveBudget(userEmail, 'total_monthly', limit);
  }
}
