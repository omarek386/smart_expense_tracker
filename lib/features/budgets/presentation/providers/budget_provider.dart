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

  BudgetNotifier(this._repository, this._ref) : super(BudgetState()) {
    fetchBudgets();
  }

  String? _getUserEmail() {
    final authState = _ref.read(authProvider);
    if (authState is AuthAuthenticated) {
      return authState.user.email;
    }
    return null;
  }

  Future<void> fetchBudgets() async {
    final email = _getUserEmail();
    if (email == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final budgets = await _repository.getBudgets(email);
      state = state.copyWith(budgets: budgets, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> updateBudget(String category, double limit) async {
    final email = _getUserEmail();
    if (email == null) return;

    try {
      await _repository.saveBudget(email, category, limit);
      await fetchBudgets();
    } catch (_) {}
  }

  Future<void> updateGlobalBudget(double limit) async {
    final email = _getUserEmail();
    if (email == null) return;

    try {
      await _repository.saveGlobalBudget(email, limit);
      await fetchBudgets();
    } catch (_) {}
  }

  double getGlobalBudget() {
    return state.budgets['__global__'] ?? 0.0;
  }

  double getBudgetForCategory(String category) {
    return state.budgets[category] ?? 0.0;
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((
  ref,
) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetNotifier(repository, ref);
});
