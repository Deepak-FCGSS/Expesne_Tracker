import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/insights/domain/entities/insights_report.dart';
import 'package:expense/features/insights/domain/repositories/insights_repository.dart';

class GenerateInsightsUseCase {
  GenerateInsightsUseCase(this._repository);

  final InsightsRepository _repository;

  Future<InsightsReport> call(List<Expense> expenses) =>
      _repository.generateInsights(expenses);
}
