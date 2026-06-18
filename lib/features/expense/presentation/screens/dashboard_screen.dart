import 'package:expense/core/constants/app_routes.dart';
import 'package:expense/core/utils/currency_formatter.dart';
import 'package:expense/core/widgets/empty_state_widget.dart';
import 'package:expense/core/widgets/error_state_widget.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/bloc/expense_state.dart';
import 'package:expense/features/expense/presentation/widgets/expense_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ExpenseBloc>().add(const LoadExpenses());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExpenseBloc, ExpenseState>(
      listener: (context, state) {
        if (state is ExpenseLoaded && state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message!)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF0F7FF),
          body: _buildBody(context, state),
          floatingActionButton: _buildFab(context),
        );
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: 'scan',
          mini: true,
          backgroundColor: const Color(0xFF42A5F5),
          foregroundColor: Colors.white,
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.receiptScanner),
          tooltip: 'Scan Receipt',
          child: const Icon(Icons.document_scanner_outlined, size: 22),
        ),
        const SizedBox(height: 10),
        FloatingActionButton.extended(
          heroTag: 'add',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.addExpense),
          icon: const Icon(Icons.add),
          label: const Text('Add Expense'),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, ExpenseState state) {
    if (state is ExpenseLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is ExpenseError) {
      return ErrorStateWidget(
        message: state.message,
        onRetry: () => context.read<ExpenseBloc>().add(const LoadExpenses()),
      );
    }
    if (state is ExpenseLoaded) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<ExpenseBloc>().add(const LoadExpenses());
        },
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, state),
            if (state.expenses.isEmpty)
              SliverFillRemaining(
                child: EmptyStateWidget(
                  title: 'No expenses yet',
                  subtitle: 'Add your first expense to get started',
                  action: FilledButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.addExpense),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Expense'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _CategoryBreakdown(expenses: state.expenses),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(
                        'Recent Expenses',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0D47A1),
                                ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.expenseList),
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverList.separated(
                  itemCount: state.recentExpenses.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final expense = state.recentExpenses[index];
                    return ExpenseCard(
                      expense: expense,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.expenseDetails,
                        arguments: expense,
                      ),
                    );
                  },
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildAppBar(BuildContext context, ExpenseLoaded state) {
    return SliverAppBar(
      expandedHeight: 220,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFF1565C0),
      surfaceTintColor: Colors.transparent,
      actions: [
        IconButton(
          icon: const Icon(Icons.history, color: Colors.white),
          tooltip: 'Expense History',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.expenseList),
        ),
        const SizedBox(width: 4),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: _HeroCard(state: state),
      ),
      title: const Text(
        'Dashboard',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});

  final ExpenseLoaded state;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Expenses',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                CurrencyFormatter.format(state.totalAmount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatChip(
                    label: '${state.expenses.length} transactions',
                    icon: Icons.receipt_long_outlined,
                  ),
                  const SizedBox(width: 10),
                  _InsightsButton(expenses: state.expenses),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightsButton extends StatelessWidget {
  const _InsightsButton({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .pushNamed(AppRoutes.insights, arguments: expenses),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 14, color: Color(0xFF1565C0)),
            const SizedBox(width: 6),
            const Text(
              'AI Insights',
              style: TextStyle(
                color: Color(0xFF1565C0),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final totals = <String, double>{};
    for (final e in expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(4).toList();
    final grandTotal = expenses.fold<double>(0, (s, e) => s + e.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending by Category',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0D47A1),
              ),
        ),
        const SizedBox(height: 12),
        Container(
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
          child: Column(
            children: top.map((entry) {
              final pct = grandTotal > 0 ? entry.value / grandTotal : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CategoryBar(
                  category: entry.key,
                  amount: entry.value,
                  percentage: pct,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.category,
    required this.amount,
    required this.percentage,
  });

  final String category;
  final double amount;
  final double percentage;

  static const _categoryColors = {
    'Food': Color(0xFFFF7043),
    'Shopping': Color(0xFFAB47BC),
    'Travel': Color(0xFF42A5F5),
    'Utilities': Color(0xFF26A69A),
    'Entertainment': Color(0xFFFFCA28),
    'Others': Color(0xFF78909C),
  };

  static const _categoryIcons = {
    'Food': Icons.restaurant,
    'Shopping': Icons.shopping_bag,
    'Travel': Icons.flight,
    'Utilities': Icons.bolt,
    'Entertainment': Icons.movie,
    'Others': Icons.receipt_long,
  };

  @override
  Widget build(BuildContext context) {
    final color = _categoryColors[category] ?? const Color(0xFF78909C);
    final icon = _categoryIcons[category] ?? Icons.receipt_long;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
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
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.format(amount),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.grey.shade100,
                  color: color,
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
