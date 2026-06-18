import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:expense/core/network/gemini_client.dart';
import 'package:expense/core/network/network_info.dart';
import 'package:expense/features/expense/data/datasources/expense_local_datasource.dart';
import 'package:expense/features/expense/data/repositories/expense_repository_impl.dart';
import 'package:expense/features/expense/domain/repositories/expense_repository.dart';
import 'package:expense/features/expense/domain/usecases/expense_usecases.dart';
import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/insights/data/repositories/insights_repository_impl.dart';
import 'package:expense/features/insights/domain/repositories/insights_repository.dart';
import 'package:expense/features/insights/domain/usecases/generate_insights_usecase.dart';
import 'package:expense/features/insights/presentation/bloc/insights_bloc.dart';
import 'package:expense/features/receipt_scanner/data/repositories/receipt_scanner_repository_impl.dart';
import 'package:expense/features/receipt_scanner/domain/repositories/receipt_scanner_repository.dart';
import 'package:expense/features/receipt_scanner/domain/usecases/scan_receipt_usecase.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );
  sl.registerLazySingleton<GeminiClient>(() => GeminiClient());

  // Expense
  sl.registerLazySingleton<ExpenseLocalDataSource>(
    ExpenseLocalDataSourceImpl.new,
  );
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl<ExpenseLocalDataSource>()),
  );
  sl.registerLazySingleton(() => GetExpensesUseCase(sl<ExpenseRepository>()));
  sl.registerLazySingleton(() => AddExpenseUseCase(sl<ExpenseRepository>()));
  sl.registerLazySingleton(() => UpdateExpenseUseCase(sl<ExpenseRepository>()));
  sl.registerLazySingleton(() => DeleteExpenseUseCase(sl<ExpenseRepository>()));
  sl.registerLazySingleton(() => GetExpenseByIdUseCase(sl<ExpenseRepository>()));
  sl.registerFactory(
    () => ExpenseBloc(
      getExpenses: sl<GetExpensesUseCase>(),
      addExpense: sl<AddExpenseUseCase>(),
      updateExpense: sl<UpdateExpenseUseCase>(),
      deleteExpense: sl<DeleteExpenseUseCase>(),
    ),
  );

  // Receipt Scanner
  sl.registerLazySingleton<ReceiptScannerRepository>(
    () => ReceiptScannerRepositoryImpl(
      geminiClient: sl<GeminiClient>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(
    () => ScanReceiptUseCase(sl<ReceiptScannerRepository>()),
  );
  sl.registerFactory(
    () => ReceiptScannerBloc(scanReceipt: sl<ScanReceiptUseCase>()),
  );

  // Insights
  sl.registerLazySingleton<InsightsRepository>(
    () => InsightsRepositoryImpl(
      geminiClient: sl<GeminiClient>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(
    () => GenerateInsightsUseCase(sl<InsightsRepository>()),
  );
  sl.registerFactory(
    () => InsightsBloc(generateInsights: sl<GenerateInsightsUseCase>()),
  );
}
