import 'package:hive/hive.dart';
import '../../domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  static const String _boxName = 'user_budgets_box';
  static const String _globalKey = '__global__';

  @override
  Future<Map<String, double>> getBudgets(String userEmail) async {
    final box = await Hive.openBox(_boxName);
    final key = "${userEmail}_budgets";
    final data = box.get(key);
    if (data == null) return {};

    final Map<dynamic, dynamic> rawMap = data as Map;
    return rawMap.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
  }

  @override
  Future<void> saveBudget(
    String userEmail,
    String category,
    double limit,
  ) async {
    final box = await Hive.openBox(_boxName);
    final key = "${userEmail}_budgets";
    final current = await getBudgets(userEmail);

    current[category] = limit;
    await box.put(key, current);
  }

  @override
  Future<void> saveGlobalBudget(String userEmail, double limit) async {
    await saveBudget(userEmail, _globalKey, limit);
  }
}
