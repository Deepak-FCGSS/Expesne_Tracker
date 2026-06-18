import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/widgets/expense_form.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiptReviewScreen extends StatelessWidget {
  const ReceiptReviewScreen({super.key, required this.scanResult});

  final ReceiptSuccess scanResult;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Extracted Data')),
      body: Column(
        children: [
          if (scanResult.warning != null)
            MaterialBanner(
              content: Text(scanResult.warning!),
              leading: const Icon(Icons.info_outline),
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
              actions: const [SizedBox.shrink()],
            ),
          Expanded(
            child: ExpenseForm(
              receiptData: scanResult.data,
              onSubmit: (expense) async {
                context.read<ExpenseBloc>().add(AddExpense(expense));
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
