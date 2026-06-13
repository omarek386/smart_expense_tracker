import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/repositories/budget_repository.dart';

class BudgetState {
  final Map<String, double> budgets;
  final bool isLoading;

  BudgetState({this.budgets = const {}, this.isLoading = false});

  BudgetState copyWith({Map<String, double>? budgets, bool? isLoading}) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepositoryImpl();
});

class BudgetNotifier extends StateNotifier<BudgetState> {
  final BudgetRepository _repository;
  final Ref _ref;
  StreamSubscription<Map<String, double>>? _subscription;

  BudgetNotifier(this._repository, this._ref) : super(BudgetState()) {
    _listenToBudgetsStream();
  }

  String? _getUserEmail() {
    final authState = _ref.read(authProvider);
    if (authState is AuthAuthenticated) {
      return authState.user.email;
    }
    return null;
  }

  void _listenToBudgetsStream() {
    final email = _getUserEmail();
    if (email == null) {
      debugPrint("BudgetNotifier: No user email found, skipping stream.");
      return;
    }

    debugPrint("BudgetNotifier: Listening to budgets stream for $email");
    state = state.copyWith(isLoading: true);
    _subscription?.cancel();
    _subscription = _repository
        .getBudgetsStream(email)
        .listen(
          (budgets) {
            debugPrint("BudgetNotifier: Loaded budgets: $budgets");
            state = state.copyWith(budgets: budgets, isLoading: false);
          },
          onError: (e) {
            debugPrint("BudgetNotifier: Error listening to budgets: $e");
            state = state.copyWith(isLoading: false);
          },
        );
  }

  Future<void> updateBudget(String category, double limit) async {
    final email = _getUserEmail();
    if (email == null) return;

    try {
      debugPrint("BudgetNotifier: Saving category budget: $category = $limit");
      await _repository.saveBudget(email, category, limit);
    } catch (e) {
      debugPrint("BudgetNotifier: Error saving category budget: $e");
    }
  }

  Future<void> updateGlobalBudget(double limit) async {
    final email = _getUserEmail();
    if (email == null) return;

    try {
      debugPrint("BudgetNotifier: Saving global budget: $limit");
      await _repository.saveGlobalBudget(email, limit);
    } catch (e) {
      debugPrint("BudgetNotifier: Error saving global budget: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  double getGlobalBudget() {
    return state.budgets['total_monthly'] ?? 0.0;
  }

  double getBudgetForCategory(String category) {
    return state.budgets[category] ?? 0.0;
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((
  ref,
) {
  final repository = ref.watch(budgetRepositoryProvider);
  ref.watch(
    authProvider,
  ); // Automatically re-initialize when active session changes
  return BudgetNotifier(repository, ref);
});
