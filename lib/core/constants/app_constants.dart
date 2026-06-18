class AppConstants {
  AppConstants._();

  static const String appName = 'Expense Tracker';

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AQ.Ab8RN6KOOjhvDwuZzTcCAwSO-wM3-TLoYsABSv586Qk0Q2vfIQ',
  );

  static const String geminiModel = 'gemini-2.5-flash';
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  static const int apiTimeoutSeconds = 30;
  static const int splashDurationMs = 2000;

  static const List<String> categories = [
    'Food',
    'Shopping',
    'Travel',
    'Utilities',
    'Entertainment',
    'Others',
  ];
}
