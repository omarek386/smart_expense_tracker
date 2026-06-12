import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

class TransactionState {
  final List<TransactionEntity> allTransactions;
  final List<TransactionEntity> filteredTransactions;
  final String searchQuery;
  final List<String> selectedCategories;
  final DateTimeRange? selectedDateRange;
  final String? selectedType; // null = all, 'income', 'expense'
  final bool isLoading;

  TransactionState({
    this.allTransactions = const [],
    this.filteredTransactions = const [],
    this.searchQuery = "",
    this.selectedCategories = const [],
    this.selectedDateRange,
    this.selectedType,
    this.isLoading = false,
  });

  TransactionState copyWith({
    List<TransactionEntity>? allTransactions,
    List<TransactionEntity>? filteredTransactions,
    String? searchQuery,
    List<String>? selectedCategories,
    DateTimeRange? selectedDateRange,
    String? selectedType,
    bool? isLoading,
  }) {
    return TransactionState(
      allTransactions: allTransactions ?? this.allTransactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      selectedDateRange: selectedDateRange ?? this.selectedDateRange,
      selectedType: selectedType ?? this.selectedType,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl();
});

class TransactionNotifier extends StateNotifier<TransactionState> {
  final TransactionRepository _repository;
  final Ref _ref;

  TransactionNotifier(this._repository, this._ref) : super(TransactionState()) {
    fetchTransactions();
  }

  String? _getUserEmail() {
    final authState = _ref.read(authProvider);
    if (authState is AuthAuthenticated) {
      return authState.user.email;
    }
    return null;
  }

  Future<void> fetchTransactions() async {
    final email = _getUserEmail();
    if (email == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final txs = await _repository.getTransactions(email);
      state = state.copyWith(allTransactions: txs, isLoading: false);
      _applyFilters();
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addOrUpdateTransaction(TransactionEntity transaction) async {
    final email = _getUserEmail();
    if (email == null) return;

    try {
      await _repository.saveTransaction(email, transaction);
      await fetchTransactions();

      // Check budget thresholds if this is an expense
      if (transaction.isExpense) {
        _checkBudgetAlerts(transaction.category);
      }
    } catch (_) {}
  }

  Future<void> removeTransaction(String id) async {
    final email = _getUserEmail();
    if (email == null) return;

    try {
      await _repository.deleteTransaction(email, id);
      await fetchTransactions();
    } catch (_) {}
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  void toggleCategory(String category) {
    final current = List<String>.from(state.selectedCategories);
    if (current.contains(category)) {
      current.remove(category);
    } else {
      current.add(category);
    }
    state = state.copyWith(selectedCategories: current);
    _applyFilters();
  }

  void setDateRange(DateTimeRange? range) {
    state = state.copyWith(selectedDateRange: range);
    _applyFilters();
  }

  void setTypeFilter(String? type) {
    state = state.copyWith(selectedType: type);
    _applyFilters();
  }

  void clearFilters() {
    state = state.copyWith(
      searchQuery: "",
      selectedCategories: const [],
      selectedDateRange: null,
      selectedType: null,
    );
    _applyFilters();
  }

  void _applyFilters() {
    List<TransactionEntity> list = List.from(state.allTransactions);

    // Filter by type
    if (state.selectedType != null) {
      list = list.where((tx) => tx.type == state.selectedType).toList();
    }

    // Filter by categories
    if (state.selectedCategories.isNotEmpty) {
      list = list
          .where((tx) => state.selectedCategories.contains(tx.category))
          .toList();
    }

    // Filter by date range
    if (state.selectedDateRange != null) {
      final start = state.selectedDateRange!.start;
      final end = state.selectedDateRange!.end.add(
        const Duration(days: 1),
      ); // inclusive of end day
      list = list
          .where((tx) => tx.date.isAfter(start) && tx.date.isBefore(end))
          .toList();
    }

    // Filter by text search (matches description or category)
    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      list = list.where((tx) {
        return tx.description.toLowerCase().contains(q) ||
            tx.category.toLowerCase().contains(q) ||
            tx.paymentMethod.toLowerCase().contains(q);
      }).toList();
    }

    state = state.copyWith(filteredTransactions: list);
  }

  /// Triggers local notification if category budget exceeds limits (80% or 100%)
  Future<void> _checkBudgetAlerts(String category) async {
    final now = DateTime.now();
    // Sum active month category expenses
    final double categorySpent = state.allTransactions
        .where(
          (tx) =>
              tx.isExpense &&
              tx.category == category &&
              tx.date.year == now.year &&
              tx.date.month == now.month,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);

    final budgets = await _ref
        .read(budgetRepositoryProvider)
        .getBudgets(_getUserEmail() ?? "");
    final budgetLimit = budgets[category] ?? 0.0;

    if (budgetLimit > 0) {
      await NotificationService().checkAndNotifyBudget(
        category,
        categorySpent,
        budgetLimit,
      );
    }
  }
}

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
      final repository = ref.watch(transactionRepositoryProvider);
      return TransactionNotifier(repository, ref);
    });
