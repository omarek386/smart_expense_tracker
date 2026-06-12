abstract class BudgetRepository {
  Future<Map<String, double>> getBudgets(String userEmail);
  Future<void> saveBudget(String userEmail, String category, double limit);
  Future<void> saveGlobalBudget(String userEmail, double limit);
}
