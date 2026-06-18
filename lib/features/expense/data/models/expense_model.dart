import 'package:expense/core/utils/date_formatter.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    super.id,
    required super.title,
    super.merchantName,
    required super.amount,
    required super.date,
    required super.category,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ExpenseModel.fromEntity(Expense expense) {
    return ExpenseModel(
      id: expense.id,
      title: expense.title,
      merchantName: expense.merchantName,
      amount: expense.amount,
      date: expense.date,
      category: expense.category,
      notes: expense.notes,
      createdAt: expense.createdAt,
      updatedAt: expense.updatedAt,
    );
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      merchantName: map['merchant_name'] as String?,
      amount: (map['amount'] as num).toDouble(),
      date: DateFormatter.fromIso(map['date'] as String) ?? DateTime.now(),
      category: map['category'] as String,
      notes: map['notes'] as String?,
      createdAt:
          DateTime.tryParse(map['created_at'] as String) ?? DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'merchant_name': merchantName,
      'amount': amount,
      'date': DateFormatter.toIso(date),
      'category': category,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Expense toEntity() => this;
}
