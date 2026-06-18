import 'package:expense/core/constants/error_messages.dart';
import 'package:expense/features/expense/domain/usecases/expense_usecases.dart';
import 'package:expense/features/expense/presentation/bloc/expense_event.dart';
import 'package:expense/features/expense/presentation/bloc/expense_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  ExpenseBloc({
    required GetExpensesUseCase getExpenses,
    required AddExpenseUseCase addExpense,
    required UpdateExpenseUseCase updateExpense,
    required DeleteExpenseUseCase deleteExpense,
  })  : _getExpenses = getExpenses,
        _addExpense = addExpense,
        _updateExpense = updateExpense,
        _deleteExpense = deleteExpense,
        super(const ExpenseInitial()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<AddExpense>(_onAddExpense);
    on<UpdateExpense>(_onUpdateExpense);
    on<DeleteExpense>(_onDeleteExpense);
  }

  final GetExpensesUseCase _getExpenses;
  final AddExpenseUseCase _addExpense;
  final UpdateExpenseUseCase _updateExpense;
  final DeleteExpenseUseCase _deleteExpense;

  Future<void> _onLoadExpenses(
    LoadExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseLoading());
    try {
      final expenses = await _getExpenses();
      emit(ExpenseLoaded(expenses));
    } catch (_) {
      emit(const ExpenseError(ErrorMessages.genericError));
    }
  }

  Future<void> _onAddExpense(
    AddExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseLoading());
    try {
      await _addExpense(event.expense);
      final expenses = await _getExpenses();
      emit(ExpenseLoaded(expenses, message: ErrorMessages.expenseSaved));
    } catch (_) {
      emit(const ExpenseError(ErrorMessages.genericError));
    }
  }

  Future<void> _onUpdateExpense(
    UpdateExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseLoading());
    try {
      await _updateExpense(event.expense);
      final expenses = await _getExpenses();
      emit(ExpenseLoaded(expenses, message: ErrorMessages.expenseUpdated));
    } catch (_) {
      emit(const ExpenseError(ErrorMessages.genericError));
    }
  }

  Future<void> _onDeleteExpense(
    DeleteExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseLoading());
    try {
      await _deleteExpense(event.id);
      final expenses = await _getExpenses();
      emit(ExpenseLoaded(expenses, message: ErrorMessages.expenseDeleted));
    } catch (_) {
      emit(const ExpenseError(ErrorMessages.genericError));
    }
  }
}
