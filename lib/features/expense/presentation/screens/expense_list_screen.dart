import 'package:expense/core/constants/app_routes.dart';
import 'package:expense/core/widgets/empty_state_widget.dart';
import 'package:expense/core/widgets/error_state_widget.dart';
import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/bloc/expense_state.dart';
import 'package:expense/features/expense/presentation/widgets/expense_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense History')),
      body: BlocBuilder<ExpenseBloc, ExpenseState>(
        builder: (context, state) {
          if (state is ExpenseLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ExpenseError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () =>
                  context.read<ExpenseBloc>().add(const LoadExpenses()),
            );
          }
          if (state is ExpenseLoaded) {
            if (state.expenses.isEmpty) {
              return const EmptyStateWidget(title: 'No expenses found');
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ExpenseBloc>().add(const LoadExpenses());
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.expenses.length,
                separatorBuilder: (_, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final expense = state.expenses[index];
                  return ExpenseCard(
                    expense: expense,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.expenseDetails,
                      arguments: expense,
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
