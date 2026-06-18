import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  const Expense({
    this.id,
    required this.title,
    this.merchantName,
    required this.amount,
    required this.date,
    required this.category,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final String? merchantName;
  final double amount;
  final DateTime date;
  final String category;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayTitle =>
      (merchantName != null && merchantName!.isNotEmpty) ? merchantName! : title;

  Expense copyWith({
    int? id,
    String? title,
    String? merchantName,
    double? amount,
    DateTime? date,
    String? category,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      merchantName: merchantName ?? this.merchantName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        merchantName,
        amount,
        date,
        category,
        notes,
        createdAt,
        updatedAt,
      ];
}
