import 'package:expense/core/constants/app_constants.dart';
import 'package:expense/core/utils/date_formatter.dart';
import 'package:expense/core/utils/validators.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/receipt_scanner/domain/entities/receipt_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({
    super.key,
    this.expense,
    this.receiptData,
    this.submitLabel = 'Save Expense',
    required this.onSubmit,
  });

  final Expense? expense;
  final ReceiptData? receiptData;
  final String submitLabel;
  final Future<void> Function(Expense expense) onSubmit;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  DateTime? _selectedDate;
  String? _selectedCategory;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    final receipt = widget.receiptData;

    _titleController = TextEditingController(
      text: expense?.title ?? receipt?.merchantName ?? '',
    );
    _amountController = TextEditingController(
      text: expense != null
          ? expense.amount.toStringAsFixed(
              expense.amount.truncateToDouble() == expense.amount ? 0 : 2,
            )
          : receipt?.amount?.toString() ?? '',
    );
    _notesController = TextEditingController(
      text: expense?.notes ?? receipt?.notes ?? '',
    );
    _selectedDate = expense?.date ?? receipt?.date ?? DateTime.now();
    _selectedCategory = expense?.category ?? receipt?.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    final validation = Validators.validateExpenseForm(
      ExpenseFormData(
        title: _titleController.text,
        amountText: _amountController.text,
        date: _selectedDate,
        category: _selectedCategory,
        notes: _notesController.text,
      ),
    );

    if (!validation.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validation.error!)),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final now = DateTime.now();
    final amount = double.parse(_amountController.text.trim());
    final title = _titleController.text.trim();
    final expense = Expense(
      id: widget.expense?.id,
      title: title,
      merchantName: title,
      amount: amount,
      date: _selectedDate!,
      category: _selectedCategory!,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: widget.expense?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      await widget.onSubmit(expense);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Title',
              prefixIcon: Icon(Icons.storefront_outlined),
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amountController,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
              child: Text(
                _selectedDate != null
                    ? DateFormatter.toDisplay(_selectedDate!)
                    : 'Select date',
              ),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Category',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            hint: const Text('Select category'),
            items: AppConstants.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (value) => setState(() => _selectedCategory = value),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes (Optional)',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
