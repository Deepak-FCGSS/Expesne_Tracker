import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/widgets/expense_form.dart';
import 'package:expense/features/receipt_scanner/domain/entities/receipt_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key, this.receiptData});

  final ReceiptData? receiptData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(receiptData != null ? 'Review Expense' : 'Add Expense'),
      ),
      body: ExpenseForm(
        receiptData: receiptData,
        onSubmit: (expense) async {
          context.read<ExpenseBloc>().add(AddExpense(expense));
          if (context.mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
      ),
    );
  }
}
