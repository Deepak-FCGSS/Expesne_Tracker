import 'package:expense/core/utils/currency_formatter.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/insights/presentation/bloc/insights_bloc.dart';
import 'package:expense/features/insights/presentation/bloc/insights_event.dart';
import 'package:expense/features/insights/presentation/bloc/insights_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, required this.expenses});

  final List<Expense> expenses;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<InsightsBloc>().add(GenerateInsights(widget.expenses));
  }

  void _regenerate() {
    context.read<InsightsBloc>().add(GenerateInsights(widget.expenses));
  }

  @override
  Widget build(BuildContext context) {
    final stats = _LocalStats.from(widget.expenses);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      appBar: AppBar(
        title: const Text('Spending Insights'),
        actions: [
          BlocBuilder<InsightsBloc, InsightsState>(
            builder: (context, state) {
              if (state is InsightsLoaded) {
                return IconButton(
                  icon: const Icon(Icons.refresh_outlined),
                  tooltip: 'Regenerate AI report',
                  onPressed: _regenerate,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Total summary ──────────────────────────────
            _TotalCard(stats: stats),
            const SizedBox(height: 16),

            // ── Today's spending ───────────────────────────
            _SectionTitle(title: "Today's Spending"),
            const SizedBox(height: 10),
            _TodaySpendingCard(stats: stats),
            const SizedBox(height: 16),

            // ── Category breakdown ─────────────────────────
            _SectionTitle(title: 'Category Breakdown'),
            const SizedBox(height: 10),
            _CategoryBreakdownCard(stats: stats),
            const SizedBox(height: 16),

            // ── Top expenses ───────────────────────────────
            _SectionTitle(title: 'Largest Expenses'),
            const SizedBox(height: 10),
            _TopExpensesCard(expenses: stats.topExpenses),
            const SizedBox(height: 16),

            // ── Weekly trend ───────────────────────────────
            if (stats.weeklyTotals.isNotEmpty) ...[
              _SectionTitle(title: 'Weekly Trend'),
              const SizedBox(height: 10),
              _WeeklyTrendCard(weeklyTotals: stats.weeklyTotals),
              const SizedBox(height: 16),
            ],

            // ── Monthly trend ──────────────────────────────
            if (stats.monthlyTotals.length >= 2) ...[
              _SectionTitle(title: 'Monthly Trend'),
              const SizedBox(height: 10),
              _MonthlyTrendCard(monthlyTotals: stats.monthlyTotals),
              const SizedBox(height: 16),
            ],

            // ── Yearly trend ───────────────────────────────
            if (stats.yearlyTotals.length >= 2) ...[
              _SectionTitle(title: 'Yearly Trend'),
              const SizedBox(height: 10),
              _YearlyTrendCard(yearlyTotals: stats.yearlyTotals),
              const SizedBox(height: 16),
            ],

            // ── AI-generated report ────────────────────────
            _SectionTitle(
              title: 'AI Spending Report',
              icon: Icons.auto_awesome,
            ),
            const SizedBox(height: 10),
            _AiReportSection(onRetry: _regenerate),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Local analytics helpers
// ─────────────────────────────────────────────────────────────────────────────

class _LocalStats {
  _LocalStats._({
    required this.total,
    required this.categoryTotals,
    required this.topExpenses,
    required this.monthlyTotals,
    required this.yearlyTotals,
    required this.weeklyTotals,
    required this.todayCategoryTotals,
    required this.todayTotal,
    required this.avgPerExpense,
  });

  final double total;
  final Map<String, double> categoryTotals;
  final List<Expense> topExpenses;
  final Map<String, double> monthlyTotals;
  final Map<String, double> yearlyTotals;
  final Map<String, double> weeklyTotals;
  final Map<String, double> todayCategoryTotals;
  final double todayTotal;
  final double avgPerExpense;

  factory _LocalStats.from(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return _LocalStats._(
        total: 0,
        categoryTotals: {},
        topExpenses: [],
        monthlyTotals: {},
        yearlyTotals: {},
        weeklyTotals: _emptyWeek(),
        todayCategoryTotals: {},
        todayTotal: 0,
        avgPerExpense: 0,
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    double total = 0;
    double todayTotal = 0;
    final catTotals = <String, double>{};
    final todayCatTotals = <String, double>{};
    final monthTotals = <String, double>{};
    final yearTotals = <String, double>{};
    final weeklyTotals = _emptyWeek();

    for (final e in expenses) {
      total += e.amount;
      catTotals[e.category] = (catTotals[e.category] ?? 0) + e.amount;

      final expenseDay = DateTime(e.date.year, e.date.month, e.date.day);
      final monthKey =
          '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}';
      monthTotals[monthKey] = (monthTotals[monthKey] ?? 0) + e.amount;

      final yearKey = '${e.date.year}';
      yearTotals[yearKey] = (yearTotals[yearKey] ?? 0) + e.amount;

      final dayKey = _dayKey(expenseDay);
      if (weeklyTotals.containsKey(dayKey)) {
        weeklyTotals[dayKey] = weeklyTotals[dayKey]! + e.amount;
      }

      if (expenseDay == today) {
        todayTotal += e.amount;
        todayCatTotals[e.category] =
            (todayCatTotals[e.category] ?? 0) + e.amount;
      }
    }

    final sorted = [...expenses]..sort((a, b) => b.amount.compareTo(a.amount));
    final sortedMonths = monthTotals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final sortedYears = yearTotals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return _LocalStats._(
      total: total,
      categoryTotals: catTotals,
      topExpenses: sorted.take(3).toList(),
      monthlyTotals: Map.fromEntries(sortedMonths.take(6)),
      yearlyTotals: Map.fromEntries(sortedYears.take(5)),
      weeklyTotals: weeklyTotals,
      todayCategoryTotals: todayCatTotals,
      todayTotal: todayTotal,
      avgPerExpense: total / expenses.length,
    );
  }

  static Map<String, double> _emptyWeek() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = <String, double>{};

    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      week[_dayKey(day)] = 0;
    }

    return week;
  }

  static String _dayKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: const Color(0xFF1565C0)),
          const SizedBox(width: 6),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D47A1),
          ),
        ),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.stats});

  final _LocalStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Spending',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.format(stats.total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _InfoPill(
                label:
                    'Avg ${CurrencyFormatter.format(stats.avgPerExpense)} / expense',
              ),
              const SizedBox(width: 8),
              _InfoPill(
                label: '${stats.categoryTotals.length} categories',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({required this.stats});

  final _LocalStats stats;

  static const categoryColors = {
    'Food': Color(0xFFFF7043),
    'Shopping': Color(0xFFAB47BC),
    'Travel': Color(0xFF42A5F5),
    'Utilities': Color(0xFF26A69A),
    'Entertainment': Color(0xFFFFCA28),
    'Others': Color(0xFF78909C),
  };

  static const categoryIcons = {
    'Food': Icons.restaurant,
    'Shopping': Icons.shopping_bag,
    'Travel': Icons.flight,
    'Utilities': Icons.bolt,
    'Entertainment': Icons.movie,
    'Others': Icons.receipt_long,
  };

  static Color colorFor(String category) =>
      categoryColors[category] ?? const Color(0xFF78909C);

  static IconData iconFor(String category) =>
      categoryIcons[category] ?? Icons.receipt_long;

  @override
  Widget build(BuildContext context) {
    if (stats.categoryTotals.isEmpty) {
      return const _EmptyCard(message: 'No category data');
    }

    final sorted = stats.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _WhiteCard(
      child: Column(
        children: sorted.map((entry) {
          final pct =
              stats.total > 0 ? entry.value / stats.total : 0.0;
          final color = colorFor(entry.key);
          final icon = iconFor(entry.key);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(entry.value),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: Color(0xFF1565C0),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 36,
                            child: Text(
                              '${(pct * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          backgroundColor: Colors.grey.shade100,
                          color: color,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TodaySpendingCard extends StatelessWidget {
  const _TodaySpendingCard({required this.stats});

  final _LocalStats stats;

  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayLabel =
        '${_dayNames[now.weekday - 1]}, ${now.day} ${_monthName(now.month)}';

    if (stats.todayCategoryTotals.isEmpty) {
      return _WhiteCard(
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.today_rounded,
                    color: Color(0xFF1565C0),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todayLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF0D47A1),
                        ),
                      ),
                      Text(
                        'No expenses recorded today',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final sorted = stats.todayCategoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.first.value;

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.today_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todayLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(stats.todayTotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        color: Color(0xFF0D47A1),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${sorted.length} ${sorted.length == 1 ? 'type' : 'types'}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Spending by category today',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: sorted.map((entry) {
              final color = _CategoryBreakdownCard.colorFor(entry.key);
              final icon = _CategoryBreakdownCard.iconFor(entry.key);
              final heightFraction =
                  maxVal > 0 ? entry.value / maxVal : 0.0;
              final pct = stats.todayTotal > 0
                  ? entry.value / stats.todayTotal * 100
                  : 0.0;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Text(
                        CurrencyFormatter.format(entry.value),
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        child: SizedBox(
                          height: 72 * heightFraction.clamp(0.08, 1.0),
                          width: double.infinity,
                          child: Container(color: color),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(icon, size: 14, color: color),
                      const SizedBox(height: 2),
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${pct.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 8,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return names[month];
  }
}

class _WeeklyTrendCard extends StatelessWidget {
  const _WeeklyTrendCard({required this.weeklyTotals});

  final Map<String, double> weeklyTotals;

  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final entries = weeklyTotals.entries.toList();
    final maxVal = entries.map((e) => e.value).fold(0.0, (a, b) => a > b ? a : b);
    final now = DateTime.now();
    final todayKey = _LocalStats._dayKey(
      DateTime(now.year, now.month, now.day),
    );

    return _WhiteCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: entries.map((entry) {
              final parts = entry.key.split('-');
              final day = int.tryParse(parts[2]) ?? 0;
              final month = int.tryParse(parts[1]) ?? 0;
              final heightFraction = maxVal > 0 ? entry.value / maxVal : 0.0;
              final isToday = entry.key == todayKey;
              final date = DateTime(
                int.parse(parts[0]),
                month,
                day,
              );
              final dayLabel = _dayNames[date.weekday - 1];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Text(
                        entry.value > 0
                            ? CurrencyFormatter.format(entry.value)
                            : '—',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: isToday
                              ? const Color(0xFF1565C0)
                              : Colors.grey.shade500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                        child: SizedBox(
                          height: 80 * heightFraction,
                          child: Container(
                            color: isToday
                                ? const Color(0xFF1565C0)
                                : const Color(0xFF42A5F5)
                                    .withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dayLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday
                              ? const Color(0xFF1565C0)
                              : Colors.grey.shade500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (entries.length >= 2) ...[
            const Divider(height: 20),
            _WeeklyTrendSummary(entries: entries),
          ],
        ],
      ),
    );
  }
}

class _WeeklyTrendSummary extends StatelessWidget {
  const _WeeklyTrendSummary({required this.entries});

  final List<MapEntry<String, double>> entries;

  @override
  Widget build(BuildContext context) {
    final prev = entries[entries.length - 2].value;
    final curr = entries[entries.length - 1].value;
    final diff = curr - prev;
    final pct = prev > 0 ? (diff / prev * 100).abs() : 0.0;
    final isUp = diff > 0;

    return Row(
      children: [
        Icon(
          isUp ? Icons.trending_up : Icons.trending_down,
          size: 18,
          color: isUp ? Colors.red.shade400 : Colors.green.shade500,
        ),
        const SizedBox(width: 6),
        Text(
          isUp
              ? 'Today up ${pct.toStringAsFixed(0)}% vs yesterday'
              : 'Today down ${pct.toStringAsFixed(0)}% vs yesterday',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isUp ? Colors.red.shade400 : Colors.green.shade500,
          ),
        ),
      ],
    );
  }
}

class _TopExpensesCard extends StatelessWidget {
  const _TopExpensesCard({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const _EmptyCard(message: 'No expenses yet');
    }

    return _WhiteCard(
      child: Column(
        children: expenses.asMap().entries.map((entry) {
          final i = entry.key;
          final e = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: i < expenses.length - 1 ? 12 : 0),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.displayTitle,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        e.category,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyFormatter.format(e.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(0xFF1565C0),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MonthlyTrendCard extends StatelessWidget {
  const _MonthlyTrendCard({required this.monthlyTotals});

  final Map<String, double> monthlyTotals;

  @override
  Widget build(BuildContext context) {
    final entries = monthlyTotals.entries.toList();
    final maxVal = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    final monthNames = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return _WhiteCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: entries.map((entry) {
              final parts = entry.key.split('-');
              final month = int.tryParse(parts[1]) ?? 0;
              final heightFraction = maxVal > 0 ? entry.value / maxVal : 0.0;
              final isLast = entry == entries.last;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Text(
                        CurrencyFormatter.format(entry.value),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1565C0),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4)),
                        child: SizedBox(
                          height: 80 * heightFraction,
                          child: Container(
                            color: isLast
                                ? const Color(0xFF1565C0)
                                : const Color(0xFF42A5F5)
                                    .withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        month > 0 ? monthNames[month] : '',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (entries.length >= 2) ...[
            const Divider(height: 20),
            _TrendSummary(entries: entries, periodLabel: 'month'),
          ],
        ],
      ),
    );
  }
}

class _YearlyTrendCard extends StatelessWidget {
  const _YearlyTrendCard({required this.yearlyTotals});

  final Map<String, double> yearlyTotals;

  @override
  Widget build(BuildContext context) {
    final entries = yearlyTotals.entries.toList();
    final maxVal = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return _WhiteCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: entries.map((entry) {
              final heightFraction = maxVal > 0 ? entry.value / maxVal : 0.0;
              final isLast = entry == entries.last;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Text(
                        CurrencyFormatter.format(entry.value),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1565C0),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                        child: SizedBox(
                          height: 80 * heightFraction,
                          child: Container(
                            color: isLast
                                ? const Color(0xFF1565C0)
                                : const Color(0xFF42A5F5)
                                    .withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              isLast ? FontWeight.w700 : FontWeight.w500,
                          color: isLast
                              ? const Color(0xFF1565C0)
                              : Colors.grey.shade500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (entries.length >= 2) ...[
            const Divider(height: 20),
            _TrendSummary(entries: entries, periodLabel: 'year'),
          ],
        ],
      ),
    );
  }
}

class _TrendSummary extends StatelessWidget {
  const _TrendSummary({
    required this.entries,
    this.periodLabel = 'month',
  });

  final List<MapEntry<String, double>> entries;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final prev = entries[entries.length - 2].value;
    final curr = entries[entries.length - 1].value;
    final diff = curr - prev;
    final pct = prev > 0 ? (diff / prev * 100).abs() : 0.0;
    final isUp = diff > 0;

    return Row(
      children: [
        Icon(
          isUp ? Icons.trending_up : Icons.trending_down,
          size: 18,
          color: isUp ? Colors.red.shade400 : Colors.green.shade500,
        ),
        const SizedBox(width: 6),
        Text(
          isUp
              ? 'Spending up ${pct.toStringAsFixed(0)}% vs last $periodLabel'
              : 'Spending down ${pct.toStringAsFixed(0)}% vs last $periodLabel',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isUp ? Colors.red.shade400 : Colors.green.shade500,
          ),
        ),
      ],
    );
  }
}

class _AiReportSection extends StatelessWidget {
  const _AiReportSection({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InsightsBloc, InsightsState>(
      builder: (context, state) {
        if (state is InsightsLoading) {
          return _WhiteCard(
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF1565C0),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Generating AI report...',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        if (state is InsightsFailure) {
          return _WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome,
                        size: 16, color: Colors.grey.shade400),
                    const SizedBox(width: 6),
                    Text(
                      'AI Report Unavailable',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  state.message,
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade500, height: 1.4),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry'),
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is InsightsLoaded) {
          return _AiReportDisplay(content: state.report.content);
        }

        return const SizedBox.shrink();
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AI report display
// ─────────────────────────────────────────────────────────────────────────────

class _ReportSection {
  const _ReportSection({required this.title, required this.body});

  final String title;
  final String body;
}

class _AiReportDisplay extends StatelessWidget {
  const _AiReportDisplay({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final sections = _parseReportSections(content);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Spending Report',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D47A1),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Personalized analysis by Gemini',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF78909C),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ...sections.asMap().entries.map((entry) {
              final index = entry.key;
              final section = entry.value;
              final isRecommendation = _isRecommendation(section.title);
              final isLast = index == sections.length - 1;

              if (isRecommendation) {
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                  child: _RecommendationCard(section: section),
                );
              }

              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                child: _InsightSectionTile(
                  section: section,
                  accent: _sectionAccent(section.title),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  static List<_ReportSection> _parseReportSections(String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return [];

    final parts = trimmed.split(RegExp(r'(?=\n\d+\.\s)'));
    final sections = <_ReportSection>[];

    for (final part in parts) {
      final lines = part.trim().split('\n');
      if (lines.isEmpty) continue;

      final firstLine = lines.first.trim();
      final headingMatch = RegExp(r'^\d+\.\s*(.+)$').firstMatch(firstLine);

      if (headingMatch != null) {
        final title = _cleanText(headingMatch.group(1)!);
        final body = _cleanText(lines.skip(1).join('\n').trim());
        sections.add(_ReportSection(title: title, body: body));
      } else if (sections.isEmpty && parts.length == 1) {
        sections.add(
          _ReportSection(title: 'Spending Summary', body: _cleanText(trimmed)),
        );
      }
    }

    if (sections.isEmpty) {
      return [_ReportSection(title: 'Spending Summary', body: _cleanText(trimmed))];
    }

    return sections;
  }

  static String _cleanText(String text) {
    return text
        .replaceAll(RegExp(r'\*+'), '')
        .replaceAll(RegExp(r'^#+\s*'), '')
        .trim();
  }

  static bool _isRecommendation(String title) {
    final lower = title.toLowerCase();
    return lower.contains('recommend') ||
        lower.contains('action') ||
        lower.contains('tip') ||
        lower.contains('suggestion');
  }

  static _SectionAccent _sectionAccent(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('total')) {
      return const _SectionAccent(
        color: Color(0xFF1565C0),
        icon: Icons.account_balance_wallet_rounded,
      );
    }
    if (lower.contains('category')) {
      return const _SectionAccent(
        color: Color(0xFF7E57C2),
        icon: Icons.donut_large_rounded,
      );
    }
    if (lower.contains('largest') || lower.contains('biggest')) {
      return const _SectionAccent(
        color: Color(0xFFFF7043),
        icon: Icons.receipt_long_rounded,
      );
    }
    if (lower.contains('trend')) {
      return const _SectionAccent(
        color: Color(0xFF26A69A),
        icon: Icons.show_chart_rounded,
      );
    }
    return const _SectionAccent(
      color: Color(0xFF5C6BC0),
      icon: Icons.analytics_outlined,
    );
  }
}

class _SectionAccent {
  const _SectionAccent({required this.color, required this.icon});

  final Color color;
  final IconData icon;
}

class _InsightSectionTile extends StatelessWidget {
  const _InsightSectionTile({
    required this.section,
    required this.accent,
  });

  final _ReportSection section;
  final _SectionAccent accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.color.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(accent.icon, size: 18, color: accent.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accent.color,
                    letterSpacing: 0.1,
                  ),
                ),
                if (section.body.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SelectableText(
                    section.body,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.55,
                      color: Color(0xFF37474F),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.section});

  final _ReportSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFF8E1),
            const Color(0xFFFFECB3).withValues(alpha: 0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.tips_and_updates_rounded,
              color: Color(0xFFF57F17),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Recommendation',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE65100),
                  ),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  section.body.isNotEmpty ? section.body : section.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4E342E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared card wrappers
// ─────────────────────────────────────────────────────────────────────────────

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Text(
        message,
        style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      ),
    );
  }
}
