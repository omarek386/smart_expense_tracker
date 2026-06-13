import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_expense_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_expense_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_expense_tracker/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_expense_tracker/features/budgets/domain/repositories/budget_repository.dart';
import 'package:smart_expense_tracker/features/budgets/presentation/providers/budget_provider.dart';
import 'package:smart_expense_tracker/features/transactions/domain/entities/transaction_entity.dart';
import 'package:smart_expense_tracker/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:smart_expense_tracker/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:smart_expense_tracker/main.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<UserEntity?> getCurrentUser() async => null;

  @override
  Future<UserEntity?> login(String email, String password) async => null;

  @override
  Future<bool> register(String email, String password, String name) async => false;

  @override
  Future<void> logout() async {}
}

class MockTransactionRepository implements TransactionRepository {
  @override
  Future<List<TransactionEntity>> getTransactions(String userEmail) async => [];

  @override
  Stream<List<TransactionEntity>> getTransactionsStream(String userEmail) => Stream.value([]);

  @override
  Future<void> saveTransaction(String userEmail, TransactionEntity transaction) async {}

  @override
  Future<void> deleteTransaction(String userEmail, String id) async {}
}

class MockBudgetRepository implements BudgetRepository {
  @override
  Future<Map<String, double>> getBudgets(String userEmail) async => {};

  @override
  Stream<Map<String, double>> getBudgetsStream(String userEmail) => Stream.value({});

  @override
  Future<void> saveBudget(String userEmail, String category, double limit) async {}

  @override
  Future<void> saveGlobalBudget(String userEmail, double limit) async {}
}

void main() {
  testWidgets('App renders splash screen initially', (WidgetTester tester) async {
    // Build our app and trigger a frame with mock overrides.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          transactionRepositoryProvider.overrideWithValue(MockTransactionRepository()),
          budgetRepositoryProvider.overrideWithValue(MockBudgetRepository()),
        ],
        child: const MyApp(),
      ),
    );

    // Verify that the splash screen loader is visible
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
