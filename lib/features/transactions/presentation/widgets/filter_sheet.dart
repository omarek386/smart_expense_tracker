import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/transaction_provider.dart';

class FilterSheet extends ConsumerWidget {
  const FilterSheet({super.key});

  static const List<String> categories = [
    'Food',
    'Transport',
    'Rent',
    'Salary',
    'Entertainment',
    'Shopping',
    'Utilities',
    'Other',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionProvider);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 32),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Indicator
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: theme.dividerColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Filter Transactions",
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(transactionProvider.notifier).clearFilters();
                  Navigator.pop(context);
                },
                child: const Text("Reset All"),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Transaction Type Selector
          Text(
            "Transaction Type",
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTypeButton(ref, "All", null, state.selectedType == null),
              const SizedBox(width: 10),
              _buildTypeButton(
                ref,
                "Income",
                "income",
                state.selectedType == "income",
              ),
              const SizedBox(width: 10),
              _buildTypeButton(
                ref,
                "Expense",
                "expense",
                state.selectedType == "expense",
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Category Chips
          Text(
            "Categories",
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final isSelected = state.selectedCategories.contains(cat);
              return FilterChip(
                label: Text(cat),
                selected: isSelected,
                selectedColor: AppTheme.primaryColor.withOpacity(0.15),
                checkmarkColor: AppTheme.primaryColor,
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : theme.textTheme.bodyMedium?.color,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : theme.dividerColor.withOpacity(0.1),
                  ),
                ),
                onSelected: (_) {
                  ref.read(transactionProvider.notifier).toggleCategory(cat);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Date Range Selector
          Text(
            "Date Range",
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      initialDateRange: state.selectedDateRange,
                    );
                    if (picked != null) {
                      ref
                          .read(transactionProvider.notifier)
                          .setDateRange(picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text(
                    state.selectedDateRange == null
                        ? "Select Date Range"
                        : "${DateFormat('MMM d').format(state.selectedDateRange!.start)} - ${DateFormat('MMM d').format(state.selectedDateRange!.end)}",
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (state.selectedDateRange != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    ref.read(transactionProvider.notifier).setDateRange(null);
                  },
                  icon: const Icon(Icons.clear_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: theme.dividerColor.withOpacity(0.05),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 32),

          // Apply Button
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Apply Filters"),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(
    WidgetRef ref,
    String label,
    String? typeValue,
    bool isSelected,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(transactionProvider.notifier).setTypeFilter(typeValue);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
            border: Border.all(
              color: isSelected
                  ? AppTheme.primaryColor
                  : Colors.grey.withOpacity(0.2),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
