import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/expense/domain/repositories/expense_repository.dart';

class GetExpensesUseCase {
  GetExpensesUseCase(this._repository);

  final ExpenseRepository _repository;

  Future<List<Expense>> call() => _repository.getExpenses();
}

class AddExpenseUseCase {
  AddExpenseUseCase(this._repository);

  final ExpenseRepository _repository;

  Future<Expense> call(Expense expense) => _repository.addExpense(expense);
}

class UpdateExpenseUseCase {
  UpdateExpenseUseCase(this._repository);

  final ExpenseRepository _repository;

  Future<Expense> call(Expense expense) => _repository.updateExpense(expense);
}

class DeleteExpenseUseCase {
  DeleteExpenseUseCase(this._repository);

  final ExpenseRepository _repository;

  Future<void> call(int id) => _repository.deleteExpense(id);
}

class GetExpenseByIdUseCase {
  GetExpenseByIdUseCase(this._repository);

  final ExpenseRepository _repository;

  Future<Expense?> call(int id) => _repository.getExpenseById(id);
}
