import 'package:expense/features/expense/data/datasources/expense_local_datasource.dart';
import 'package:expense/features/expense/data/models/expense_model.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/expense/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._localDataSource);

  final ExpenseLocalDataSource _localDataSource;

  @override
  Future<List<Expense>> getExpenses() async {
    final models = await _localDataSource.getExpenses();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Expense> addExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);
    final saved = await _localDataSource.insertExpense(model);
    return saved.toEntity();
  }

  @override
  Future<Expense> updateExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);
    final updated = await _localDataSource.updateExpense(model);
    return updated.toEntity();
  }

  @override
  Future<void> deleteExpense(int id) async {
    await _localDataSource.deleteExpense(id);
  }

  @override
  Future<Expense?> getExpenseById(int id) async {
    final model = await _localDataSource.getExpenseById(id);
    return model?.toEntity();
  }
}
