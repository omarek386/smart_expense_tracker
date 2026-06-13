import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _activeChartIndex = 0; // 0 = Pie Chart, 1 = Trend Line

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(analyticsProvider);
    final currency = ref.watch(currencyProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final double convertedIncome = ref.read(currencyProvider.notifier).convert(data.totalIncome);
    final double convertedExpenses = ref.read(currencyProvider.notifier).convert(data.totalExpenses);
    final double convertedSavings = convertedIncome - convertedExpenses;
    final bool hasData = data.totalIncome > 0 || data.totalExpenses > 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                "Financial Analytics",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
            ),
          ),

          // Summary Cards Row
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _buildSummaryCard(
                    title: "Total Income",
                    value: "${currency.symbol}${convertedIncome.toStringAsFixed(2)}",
                    gradient: AppTheme.incomeGradient,
                    icon: Icons.arrow_upward_rounded,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    title: "Total Expenses",
                    value: "${currency.symbol}${convertedExpenses.toStringAsFixed(2)}",
                    gradient: AppTheme.expenseGradient,
                    icon: Icons.arrow_downward_rounded,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    title: "Net Savings",
                    value: "${currency.symbol}${convertedSavings.toStringAsFixed(2)}",
                    gradient: AppTheme.accentGradient,
                    icon: Icons.savings_rounded,
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Chart Toggle Control
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.dividerColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildToggleItem(
                      0,
                      "Category Shares",
                      Icons.pie_chart_rounded,
                    ),
                    _buildToggleItem(
                      1,
                      "Monthly Trends",
                      Icons.show_chart_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Charts Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: !hasData
                      ? _buildEmptyState(theme)
                      : (_activeChartIndex == 0
                            ? _buildPieChartSection(data, theme)
                            : _buildLineChartSection(data, theme, isDark)),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required Gradient gradient,
    required IconData icon,
  }) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(icon, color: Colors.white70, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(int index, String title, IconData icon) {
    final isSelected = _activeChartIndex == index;
    final theme = Theme.of(context);

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeChartIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.cardColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? AppTheme.primaryColor : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.textTheme.bodyLarge?.color
                      : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      height: 250,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.query_stats_rounded,
            size: 64,
            color: theme.dividerColor.withOpacity(0.2),
          ),
          const SizedBox(height: 16),
          Text(
            "No Transaction Ledger Found",
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Add income or expenses to visualize trends.",
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartSection(AnalyticsData data, ThemeData theme) {
    if (data.categoryBreakdown.isEmpty) {
      return SizedBox(
        height: 250,
        child: Center(
          child: Text(
            "No expense records for category mapping",
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    final List<PieChartSectionData> sections = [];
    final List<Widget> legend = [];
    int colorIdx = 0;

    final List<Color> chartColors = [
      AppTheme.primaryColor,
      AppTheme.secondaryColor,
      AppTheme.incomeColor,
      AppTheme.warningColor,
      const Color(0xFFF43F5E), // Rose
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      Colors.blueGrey,
    ];

    final currency = ref.read(currencyProvider);

    data.categoryBreakdown.forEach((category, amountUsd) {
      final color = chartColors[colorIdx % chartColors.length];
      colorIdx++;
      
      final double amount = ref.read(currencyProvider.notifier).convert(amountUsd);
      final double totalExpenses = ref.read(currencyProvider.notifier).convert(data.totalExpenses);
      final double percentage = totalExpenses > 0 ? (amount / totalExpenses) * 100 : 0.0;

      sections.add(
        PieChartSectionData(
          value: amount,
          title: "${percentage.toStringAsFixed(0)}%",
          color: color,
          radius: 50,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );

      legend.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                "${currency.symbol}${amount.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    });

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),
        Column(children: legend),
      ],
    );
  }

  Widget _buildLineChartSection(
    AnalyticsData data,
    ThemeData theme,
    bool isDark,
  ) {
    final List<FlSpot> expenseSpots = [];
    final List<FlSpot> incomeSpots = [];
    final currencyNotifier = ref.read(currencyProvider.notifier);

    data.dailyExpenses.forEach((day, amount) {
      expenseSpots.add(FlSpot(day.toDouble(), currencyNotifier.convert(amount)));
    });

    data.dailyIncome.forEach((day, amount) {
      incomeSpots.add(FlSpot(day.toDouble(), currencyNotifier.convert(amount)));
    });

    expenseSpots.sort((a, b) => a.x.compareTo(b.x));
    incomeSpots.sort((a, b) => a.x.compareTo(b.x));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(width: 12, height: 4, color: AppTheme.incomeColor),
                const SizedBox(width: 6),
                const Text("Income", style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(width: 24),
            Row(
              children: [
                Container(width: 12, height: 4, color: AppTheme.expenseColor),
                const SizedBox(width: 6),
                const Text("Expenses", style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: theme.dividerColor.withOpacity(0.05),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 7, // show label weekly
                    getTitlesWidget: (value, meta) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          "Day ${value.toInt()}",
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 10,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                // Income Line
                LineChartBarData(
                  spots: incomeSpots,
                  isCurved: true,
                  color: AppTheme.incomeColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.incomeColor.withOpacity(0.08),
                  ),
                ),
                // Expense Line
                LineChartBarData(
                  spots: expenseSpots,
                  isCurved: true,
                  color: AppTheme.expenseColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.expenseColor.withOpacity(0.08),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
