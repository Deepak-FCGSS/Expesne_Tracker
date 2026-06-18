import 'package:expense/core/database/app_database.dart';
import 'package:expense/core/database/database_constants.dart';
import 'package:expense/features/expense/data/models/expense_model.dart';

abstract class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> getExpenses();
  Future<ExpenseModel> insertExpense(ExpenseModel expense);
  Future<ExpenseModel> updateExpense(ExpenseModel expense);
  Future<void> deleteExpense(int id);
  Future<ExpenseModel?> getExpenseById(int id);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  @override
  Future<List<ExpenseModel>> getExpenses() async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      DatabaseConstants.expensesTable,
      orderBy: 'date DESC, id DESC',
    );
    return maps.map(ExpenseModel.fromMap).toList();
  }

  @override
  Future<ExpenseModel> insertExpense(ExpenseModel expense) async {
    final db = await AppDatabase.database;
    final id = await db.insert(
      DatabaseConstants.expensesTable,
      expense.toMap(),
    );
    return ExpenseModel.fromMap({...expense.toMap(), 'id': id});
  }

  @override
  Future<ExpenseModel> updateExpense(ExpenseModel expense) async {
    final db = await AppDatabase.database;
    await db.update(
      DatabaseConstants.expensesTable,
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
    return expense;
  }

  @override
  Future<void> deleteExpense(int id) async {
    final db = await AppDatabase.database;
    await db.delete(
      DatabaseConstants.expensesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<ExpenseModel?> getExpenseById(int id) async {
    final db = await AppDatabase.database;
    final maps = await db.query(
      DatabaseConstants.expensesTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ExpenseModel.fromMap(maps.first);
  }
}
