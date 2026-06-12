import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../transactions/presentation/providers/transaction_provider.dart';

class AnalyticsData {
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final Map<String, double> categoryBreakdown; // category -> spent amount
  final Map<int, double> dailyExpenses; // day of month -> expense amount
  final Map<int, double> dailyIncome; // day of month -> income amount

  AnalyticsData({
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.categoryBreakdown,
    required this.dailyExpenses,
    required this.dailyIncome,
  });
}

final analyticsProvider = Provider<AnalyticsData>((ref) {
  final txState = ref.watch(transactionProvider);
  final now = DateTime.now();

  // Filter transactions for the current month
  final currentMonthTxs = txState.allTransactions.where((tx) {
    return tx.date.year == now.year && tx.date.month == now.month;
  }).toList();

  double totalIncome = 0.0;
  double totalExpenses = 0.0;
  final Map<String, double> categoryBreakdown = {};
  final Map<int, double> dailyExpenses = {};
  final Map<int, double> dailyIncome = {};

  // Initialize daily maps for the current month days
  final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
  for (int i = 1; i <= daysInMonth; i++) {
    dailyExpenses[i] = 0.0;
    dailyIncome[i] = 0.0;
  }

  for (final tx in currentMonthTxs) {
    final day = tx.date.day;
    if (tx.isIncome) {
      totalIncome += tx.amount;
      dailyIncome[day] = (dailyIncome[day] ?? 0.0) + tx.amount;
    } else if (tx.isExpense) {
      totalExpenses += tx.amount;
      dailyExpenses[day] = (dailyExpenses[day] ?? 0.0) + tx.amount;

      // Category breakdown
      categoryBreakdown[tx.category] =
          (categoryBreakdown[tx.category] ?? 0.0) + tx.amount;
    }
  }

  final totalSavings = totalIncome - totalExpenses;

  return AnalyticsData(
    totalIncome: totalIncome,
    totalExpenses: totalExpenses,
    totalSavings: totalSavings,
    categoryBreakdown: categoryBreakdown,
    dailyExpenses: dailyExpenses,
    dailyIncome: dailyIncome,
  );
});
