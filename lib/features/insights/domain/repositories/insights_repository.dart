import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/insights/domain/entities/insights_report.dart';

abstract class InsightsRepository {
  Future<InsightsReport> generateInsights(List<Expense> expenses);
}
