import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/widgets/expense_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditExpenseScreen extends StatelessWidget {
  const EditExpenseScreen({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Expense')),
      body: ExpenseForm(
        expense: expense,
        submitLabel: 'Update Expense',
        onSubmit: (updated) async {
          context.read<ExpenseBloc>().add(UpdateExpense(updated));
          if (context.mounted) Navigator.of(context).pop();
        },
      ),
    );
  }
}
