import 'package:equatable/equatable.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';

abstract class ExpenseState extends Equatable {
  const ExpenseState();

  @override
  List<Object?> get props => [];
}

class ExpenseInitial extends ExpenseState {
  const ExpenseInitial();
}

class ExpenseLoading extends ExpenseState {
  const ExpenseLoading();
}

class ExpenseLoaded extends ExpenseState {
  const ExpenseLoaded(this.expenses, {this.message});

  final List<Expense> expenses;
  final String? message;

  double get totalAmount =>
      expenses.fold(0, (sum, expense) => sum + expense.amount);

  List<Expense> get recentExpenses => expenses.take(5).toList();

  @override
  List<Object?> get props => [expenses, message];
}

class ExpenseError extends ExpenseState {
  const ExpenseError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
