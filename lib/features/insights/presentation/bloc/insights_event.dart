import 'package:equatable/equatable.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';

abstract class InsightsEvent extends Equatable {
  const InsightsEvent();

  @override
  List<Object?> get props => [];
}

class GenerateInsights extends InsightsEvent {
  const GenerateInsights(this.expenses);

  final List<Expense> expenses;

  @override
  List<Object?> get props => [expenses];
}

class ResetInsights extends InsightsEvent {
  const ResetInsights();
}
