class DatabaseConstants {
  DatabaseConstants._();

  static const String databaseName = 'expense_tracker.db';
  static const int databaseVersion = 1;

  static const String expensesTable = 'expenses';

  static const String createExpensesTable = '''
    CREATE TABLE $expensesTable(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      merchant_name TEXT,
      amount REAL NOT NULL,
      date TEXT NOT NULL,
      category TEXT NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''';
}
