import 'package:expense/core/utils/currency_formatter.dart';
import 'package:expense/core/utils/date_formatter.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/screens/edit_expense_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  const ExpenseDetailsScreen({super.key, required this.expense});

  final Expense expense;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ExpenseBloc>().add(DeleteExpense(expense.id!));
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EditExpenseScreen(expense: expense),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    label: 'Merchant Name',
                    value: expense.displayTitle,
                  ),
                  _DetailRow(
                    label: 'Amount',
                    value: CurrencyFormatter.format(expense.amount),
                  ),
                  _DetailRow(
                    label: 'Date',
                    value: DateFormatter.toDisplay(expense.date),
                  ),
                  _DetailRow(label: 'Category', value: expense.category),
                  _DetailRow(
                    label: 'Notes',
                    value: expense.notes ?? '-',
                  ),
                  _DetailRow(
                    label: 'Created Date',
                    value: DateFormatter.toDateTimeDisplay(expense.createdAt),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
