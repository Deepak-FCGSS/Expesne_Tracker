class ErrorMessages {
  ErrorMessages._();

  // Expense validation
  static const String amountEmpty = 'Please enter amount';
  static const String amountInvalid = 'Amount must be greater than 0';
  static const String categoryRequired = 'Please select category';
  static const String dateInvalid = 'Please select valid date';
  static const String titleRequired = 'Please enter title';

  // Receipt scanner
  static const String cameraPermissionRequired = 'Camera permission required';
  static const String galleryPermissionRequired = 'Gallery permission required';
  static const String internetRequiredForScan =
      'Internet connection required for AI scanning';
  static const String scanFailed = 'Unable to scan receipt\nPlease try again';
  static const String extractFailed =
      'Unable to extract receipt details\nPlease enter manually';
  static const String invalidReceiptImage = 'Invalid receipt image';

  // Insights
  static const String noExpensesForInsights =
      'Add expenses before generating insights';
  static const String internetRequiredForInsights =
      'Internet connection required';
  static const String insightsFailed = 'Unable to generate insights';
  static const String insightsEmpty = 'Insights unavailable\nTry again later';

  // General
  static const String genericError = 'Something went wrong';
  static const String expenseDeleted = 'Expense Deleted';
  static const String expenseSaved = 'Expense saved successfully';
  static const String expenseUpdated = 'Expense updated successfully';
}
