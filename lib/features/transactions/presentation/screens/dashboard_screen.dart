import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../analytics/presentation/screens/analytics_screen.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../budgets/presentation/screens/budget_screen.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_provider.dart';
import '../widgets/filter_sheet.dart';
import 'add_edit_transaction_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const _LedgerTab(),
    const BudgetScreen(),
    const AnalyticsScreen(),
    const _SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: theme.brightness == Brightness.dark
              ? AppTheme.darkCardBg
              : Colors.white,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              activeIcon: Icon(
                Icons.receipt_long_rounded,
                color: AppTheme.primaryColor,
              ),
              label: 'Ledger',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline_rounded),
              activeIcon: Icon(
                Icons.pie_chart_rounded,
                color: AppTheme.primaryColor,
              ),
              label: 'Budgets',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(
                Icons.bar_chart_rounded,
                color: AppTheme.primaryColor,
              ),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(
                Icons.person_rounded,
                color: AppTheme.primaryColor,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddEditTransactionScreen(),
                  ),
                );
              },
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add_rounded, size: 30),
            )
          : null,
    );
  }
}

class _LedgerTab extends ConsumerWidget {
  const _LedgerTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final txState = ref.watch(transactionProvider);
    final currency = ref.watch(currencyProvider);
    final theme = Theme.of(context);

    final String userName = authState is AuthAuthenticated
        ? authState.user.name
        : "Guest";

    // Summary calculations
    double incomeSum = 0.0;
    double expenseSum = 0.0;
    for (final tx in txState.filteredTransactions) {
      if (tx.isIncome) {
        incomeSum += tx.amount;
      } else {
        expenseSum += tx.amount;
      }
    }

    final double convertedIncome = ref
        .read(currencyProvider.notifier)
        .convert(incomeSum);
    final double convertedExpense = ref
        .read(currencyProvider.notifier)
        .convert(expenseSum);
    final double convertedNet = convertedIncome - convertedExpense;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Greeting & Month Info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hello, $userName 👋",
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMMM yyyy').format(DateTime.now()),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Balance Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Card(
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                  ),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total Balance",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${currency.symbol}${convertedNet.toStringAsFixed(2)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_downward_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Income",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      "${currency.symbol}${convertedIncome.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 36,
                            width: 1,
                            color: Colors.white.withOpacity(0.2),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Expenses",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      "${currency.symbol}${convertedExpense.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Search Bar & Filters
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        onChanged: (val) {
                          ref
                              .read(transactionProvider.notifier)
                              .setSearchQuery(val);
                        },
                        decoration: InputDecoration(
                          hintText: "Search transactions...",
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Colors.grey,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const FilterSheet(),
                      );
                    },
                    icon: Icon(
                      Icons.tune_rounded,
                      color:
                          txState.selectedCategories.isNotEmpty ||
                              txState.selectedDateRange != null ||
                              txState.selectedType != null
                          ? AppTheme.primaryColor
                          : Colors.grey[600],
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: theme.cardColor,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Transaction Ledger Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 4.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Ledger Records",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Ledger Items
          if (txState.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (txState.filteredTransactions.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notes_rounded,
                      size: 64,
                      color: theme.dividerColor.withOpacity(0.15),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No Ledger Records Found",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Click '+' to add your first transaction record.",
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final tx = txState.filteredTransactions[index];
                  return _TransactionListItem(transaction: tx);
                }, childCount: txState.filteredTransactions.length),
              ),
            ),
        ],
      ),
    );
  }
}

class _TransactionListItem extends ConsumerWidget {
  final TransactionEntity transaction;

  const _TransactionListItem({required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final theme = Theme.of(context);

    final convertedAmount = ref
        .read(currencyProvider.notifier)
        .convert(transaction.amount);
    final isInc = transaction.type == 'income';
    final formattedDate = DateFormat('MMM d, yyyy').format(transaction.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    AddEditTransactionScreen(transaction: transaction),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Category Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isInc
                        ? AppTheme.incomeColor.withOpacity(0.08)
                        : AppTheme.expenseColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getCategoryIcon(transaction.category),
                    color: isInc ? AppTheme.incomeColor : AppTheme.expenseColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),

                // Details Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.description.isNotEmpty
                            ? transaction.description
                            : transaction.category,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$formattedDate • ${transaction.paymentMethod}",
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),

                // Amount text
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${isInc ? '+' : '-'}${currency.symbol}${convertedAmount.toStringAsFixed(2)}",
                      style: TextStyle(
                        color: isInc
                            ? AppTheme.incomeColor
                            : AppTheme.expenseColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red[300],
                        size: 18,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        _confirmDelete(context, ref);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Record"),
          content: const Text(
            "Are you sure you want to delete this financial record?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(transactionProvider.notifier)
                    .removeTransaction(transaction.id);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.expenseColor,
              ),
              child: const Text("Delete"),
            ),
          ],
        );
      },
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

class _SettingsTab extends ConsumerStatefulWidget {
  const _SettingsTab();

  @override
  ConsumerState<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<_SettingsTab> {
  bool _biometricsHardware = false;
  bool _biometricsEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricSettings();
  }

  Future<void> _loadBiometricSettings() async {
    final support = await BiometricService().isHardwareSupported();
    final enabled = await BiometricService().isEnabledInSettings();
    setState(() {
      _biometricsHardware = support;
      _biometricsEnabled = enabled;
    });
  }

  Future<void> _toggleBiometrics(bool value) async {
    await BiometricService().setEnabled(value);
    setState(() {
      _biometricsEnabled = value;
    });
  }

  Future<void> _exportPdfReport(WidgetRef ref) async {
    final txState = ref.read(transactionProvider);
    final now = DateTime.now();

    // Sum active month details
    final currentMonthTxs = txState.allTransactions.where((tx) {
      return tx.date.year == now.year && tx.date.month == now.month;
    }).toList();

    double income = 0.0;
    double expenses = 0.0;
    for (final tx in currentMonthTxs) {
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expenses += tx.amount;
      }
    }

    final currency = ref.read(currencyProvider);
    final String monthName = DateFormat('MMMM_yyyy').format(now);

    final convertedTxs = currentMonthTxs.map((tx) {
      return tx.copyWith(
        amount: ref.read(currencyProvider.notifier).convert(tx.amount),
      );
    }).toList();

    final double convertedIncome = ref
        .read(currencyProvider.notifier)
        .convert(income);
    final double convertedExpense = ref
        .read(currencyProvider.notifier)
        .convert(expenses);

    await PdfService().exportTransactionLedger(
      monthName: monthName,
      transactions: convertedTxs,
      totalIncome: convertedIncome,
      totalExpenses: convertedExpense,
      totalSavings: convertedIncome - convertedExpense,
      currencySymbol: currency.symbol,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final currentTheme = ref.watch(themeProvider);
    final currency = ref.watch(currencyProvider);
    final theme = Theme.of(context);

    final String name = authState is AuthAuthenticated
        ? authState.user.name
        : "Guest User";
    final String email = authState is AuthAuthenticated
        ? authState.user.email
        : "guest@mail.com";

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title Header
            Text(
              "Account & Settings",
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Profile Greeting Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "U",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Settings Categories
            Text(
              "General Settings",
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Column(
                children: [
                  // Currency Selector Tile
                  ListTile(
                    leading: const Icon(
                      Icons.monetization_on_outlined,
                      color: AppTheme.primaryColor,
                    ),
                    title: const Text("Base Currency"),
                    trailing: DropdownButton<String>(
                      value: currency.code,
                      underline: const SizedBox(),
                      onChanged: (code) {
                        if (code != null) {
                          ref.read(currencyProvider.notifier).setCurrency(code);
                        }
                      },
                      items: CurrencyNotifier.supportedCurrencies.map((c) {
                        return DropdownMenuItem<String>(
                          value: c.code,
                          child: Text("${c.code} (${c.symbol})"),
                        );
                      }).toList(),
                    ),
                  ),
                  const Divider(height: 1),

                  // Theme Selector Tile
                  SwitchListTile(
                    secondary: const Icon(
                      Icons.dark_mode_outlined,
                      color: AppTheme.primaryColor,
                    ),
                    title: const Text("Dark Theme Mode"),
                    value: currentTheme == ThemeMode.dark,
                    onChanged: (value) {
                      ref.read(themeProvider.notifier).toggleTheme(value);
                    },
                    activeColor: AppTheme.primaryColor,
                  ),
                  const Divider(height: 1),

                  // Biometrics Toggle Tile (if supported by hardware)
                  if (_biometricsHardware) ...[
                    SwitchListTile(
                      secondary: const Icon(
                        Icons.fingerprint_rounded,
                        color: AppTheme.primaryColor,
                      ),
                      title: const Text("Biometric Login"),
                      subtitle: const Text("Fingerprint / Face ID scanner"),
                      value: _biometricsEnabled,
                      onChanged: _toggleBiometrics,
                      activeColor: AppTheme.primaryColor,
                    ),
                    const Divider(height: 1),
                  ],

                  // PDF Ledger Export Tile
                  ListTile(
                    leading: const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppTheme.primaryColor,
                    ),
                    title: const Text("Export Monthly PDF Ledger"),
                    subtitle: const Text("Download printable PDF document"),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () => _exportPdfReport(ref),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Sign out Button
            ElevatedButton.icon(
              onPressed: () {
                ref.read(authProvider.notifier).logout();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text("Sign Out"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.expenseColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
