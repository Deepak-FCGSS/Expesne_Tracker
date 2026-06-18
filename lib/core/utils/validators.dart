import 'package:expense/core/constants/app_constants.dart';
import 'package:expense/core/constants/error_messages.dart';
import 'package:expense/core/utils/date_formatter.dart';

class ExpenseFormData {
  const ExpenseFormData({
    required this.title,
    required this.amountText,
    required this.date,
    required this.category,
    this.notes,
  });

  final String title;
  final String amountText;
  final DateTime? date;
  final String? category;
  final String? notes;
}

class ValidationResult {
  const ValidationResult({this.error});

  final String? error;

  bool get isValid => error == null;
}

class Validators {
  Validators._();

  static ValidationResult validateExpenseForm(ExpenseFormData data) {
    if (data.title.trim().isEmpty) {
      return const ValidationResult(error: ErrorMessages.titleRequired);
    }
    if (data.amountText.trim().isEmpty) {
      return const ValidationResult(error: ErrorMessages.amountEmpty);
    }
    final amount = double.tryParse(data.amountText.trim());
    if (amount == null || amount <= 0) {
      return const ValidationResult(error: ErrorMessages.amountInvalid);
    }
    if (data.category == null || data.category!.isEmpty) {
      return const ValidationResult(error: ErrorMessages.categoryRequired);
    }
    if (data.date == null) {
      return const ValidationResult(error: ErrorMessages.dateInvalid);
    }
    if (!AppConstants.categories.contains(data.category)) {
      return const ValidationResult(error: ErrorMessages.categoryRequired);
    }
    return const ValidationResult();
  }

  static bool isValidCategory(String? category) {
    return category != null && AppConstants.categories.contains(category);
  }

  static DateTime? parseDate(String? value) => DateFormatter.fromIso(value);
}
