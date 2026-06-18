import 'dart:convert';

import 'package:expense/core/constants/error_messages.dart';
import 'package:expense/core/network/api_exception.dart';
import 'package:expense/core/network/gemini_client.dart';
import 'package:expense/core/network/network_info.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/insights/domain/entities/insights_report.dart';
import 'package:expense/features/insights/domain/repositories/insights_repository.dart';

class InsightsRepositoryImpl implements InsightsRepository {
  InsightsRepositoryImpl({
    required GeminiClient geminiClient,
    required NetworkInfo networkInfo,
  })  : _geminiClient = geminiClient,
        _networkInfo = networkInfo;

  final GeminiClient _geminiClient;
  final NetworkInfo _networkInfo;

  @override
  Future<InsightsReport> generateInsights(List<Expense> expenses) async {
    if (expenses.isEmpty) {
      throw Exception(ErrorMessages.noExpensesForInsights);
    }

    if (!await _networkInfo.isConnected) {
      throw Exception(ErrorMessages.internetRequiredForInsights);
    }

    final payload = expenses
        .map((e) => {
              'amount': e.amount,
              'category': e.category,
              'date': e.date.toIso8601String(),
              'title': e.displayTitle,
            })
        .toList();

    const instructions = '''
Analyze these expenses and provide a clear spending report with:
1. Total Spending
2. Category Breakdown
3. Largest Expense
4. Spending Trends
5. One Actionable Recommendation

Use Indian Rupee (₹) formatting. Be concise and readable.
''';

    try {
      final response = await _geminiClient.generateText(
        prompt: '$instructions\n\nExpenses JSON:\n${jsonEncode(payload)}',
      );

      if (response.trim().isEmpty) {
        throw Exception(ErrorMessages.insightsEmpty);
      }

      return InsightsReport(content: response);
    } on ApiException {
      throw Exception(ErrorMessages.insightsFailed);
    } catch (e) {
      if (e is Exception &&
          (e.toString().contains('expenses') ||
              e.toString().contains('Internet') ||
              e.toString().contains('Insights unavailable'))) {
        rethrow;
      }
      throw Exception(ErrorMessages.insightsFailed);
    }
  }
}
