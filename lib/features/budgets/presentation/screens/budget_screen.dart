import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../transactions/presentation/providers/transaction_provider.dart';
import '../providers/budget_provider.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final List<String> _categories = [
    'Food',
    'Transport',
    'Rent',
    'Entertainment',
    'Shopping',
    'Utilities',
    'Other',
  ];

  void _showSetGlobalBudgetDialog(double currentLimit) {
    final controller = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toString() : "",
    );
    final currency = ref.read(currencyProvider);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Set Monthly Budget"),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: "Enter maximum limit",
              prefixText: "${currency.symbol} ",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final double? newLimit = double.tryParse(controller.text);
                if (newLimit != null && newLimit >= 0) {
                  final double limitInUsd = newLimit / currency.rateToUsd;
                  ref
                      .read(budgetProvider.notifier)
                      .updateGlobalBudget(limitInUsd);
                }
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showSetCategoryBudgetDialog(String category, double currentLimit) {
    final controller = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toString() : "",
    );
    final currency = ref.read(currencyProvider);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Set budget for $category"),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: "Enter budget limit",
              prefixText: "${currency.symbol} ",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final double? newLimit = double.tryParse(controller.text);
                if (newLimit != null && newLimit >= 0) {
                  final double limitInUsd = newLimit / currency.rateToUsd;
                  ref
                      .read(budgetProvider.notifier)
                      .updateBudget(category, limitInUsd);
                }
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetState = ref.watch(budgetProvider);
    final transactionState = ref.watch(transactionProvider);
    final currency = ref.watch(currencyProvider);
    final theme = Theme.of(context);

    final now = DateTime.now();

    // Calculate total expenses for the current month in USD
    final double monthlyExpensesUsd = transactionState.allTransactions
        .where(
          (tx) =>
              tx.isExpense &&
              tx.date.year == now.year &&
              tx.date.month == now.month,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);

    // Convert values to selected currency
    final double monthlyExpenses = ref.read(currencyProvider.notifier).convert(monthlyExpensesUsd);
    final double globalBudgetUsd = budgetState.budgets['total_monthly'] ?? 0.0;
    final double globalBudget = ref.read(currencyProvider.notifier).convert(globalBudgetUsd);
    
    final double globalRemaining = globalBudget - monthlyExpenses;
    final double globalPercent = globalBudget > 0
        ? (monthlyExpenses / globalBudget)
        : 0.0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Custom Elegant AppBar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                "Budgets & Limits",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
            ),
          ),

          // Global Monthly Budget Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(gradient: AppTheme.primaryGradient),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Monthly Budget Limit",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () =>
                                _showSetGlobalBudgetDialog(globalBudget),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        globalBudget > 0
                            ? "${currency.symbol}${globalBudget.toStringAsFixed(2)}"
                            : "Not Configured",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (globalBudget > 0) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Spent: ${currency.symbol}${monthlyExpenses.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              "Remaining: ${currency.symbol}${globalRemaining.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: globalRemaining < 0
                                    ? Colors.redAccent[100]
                                    : Colors.white70,
                                fontSize: 13,
                                fontWeight: globalRemaining < 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: globalPercent > 1.0 ? 1.0 : globalPercent,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              globalPercent >= 1.0
                                  ? AppTheme.expenseColor
                                  : (globalPercent >= 0.8
                                        ? AppTheme.warningColor
                                        : Colors.white),
                            ),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${(globalPercent * 100).toStringAsFixed(0)}% consumed",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Category Budgets Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Category Budgets",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Category Budgets List
          SliverPadding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final cat = _categories[index];
                final double limitUsd = budgetState.budgets[cat] ?? 0.0;
                final double limit = ref.read(currencyProvider.notifier).convert(limitUsd);

                // Compute active monthly expense for this specific category in USD
                final double spentUsd = transactionState.allTransactions
                    .where(
                      (tx) =>
                          tx.isExpense &&
                          tx.category == cat &&
                          tx.date.year == now.year &&
                          tx.date.month == now.month,
                    )
                    .fold(0.0, (sum, tx) => sum + tx.amount);
                final double spent = ref.read(currencyProvider.notifier).convert(spentUsd);

                final double percent = limit > 0 ? (spent / limit) : 0.0;
                final double remaining = limit - spent;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withOpacity(
                                        0.08,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _getCategoryIcon(cat),
                                      color: AppTheme.primaryColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Text(
                                    cat,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _showSetCategoryBudgetDialog(cat, limit),
                                icon: const Icon(
                                  Icons.add_road_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  limit > 0
                                      ? "${currency.symbol}${limit.toStringAsFixed(0)}"
                                      : "Set Limit",
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (limit > 0) ...[
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Spent: ${currency.symbol}${spent.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.textTheme.bodyMedium?.color,
                                  ),
                                ),
                                Text(
                                  remaining >= 0
                                      ? "Remaining: ${currency.symbol}${remaining.toStringAsFixed(2)}"
                                      : "Overspent: ${currency.symbol}${remaining.abs().toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: remaining < 0
                                        ? AppTheme.expenseColor
                                        : theme.textTheme.bodyMedium?.color,
                                    fontWeight: remaining < 0
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: percent > 1.0 ? 1.0 : percent,
                                backgroundColor: theme.dividerColor.withOpacity(
                                  0.05,
                                ),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  percent >= 1.0
                                      ? AppTheme.expenseColor
                                      : (percent >= 0.8
                                            ? AppTheme.warningColor
                                            : AppTheme.primaryColor),
                                ),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "${(percent * 100).toStringAsFixed(0)}% consumed",
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }, childCount: _categories.length),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Rent':
        return Icons.home_rounded;
      case 'Salary':
        return Icons.attach_money_rounded;
      case 'Entertainment':
        return Icons.movie_creation_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Utilities':
        return Icons.electric_bolt_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
