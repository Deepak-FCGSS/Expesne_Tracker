import 'package:expense/core/constants/app_constants.dart';
import 'package:expense/core/constants/app_routes.dart';
import 'package:expense/core/di/injection.dart';
import 'package:expense/core/theme/app_theme.dart';
import 'package:expense/features/expense/domain/entities/expense.dart';
import 'package:expense/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:expense/features/expense/presentation/screens/add_expense_screen.dart';
import 'package:expense/features/expense/presentation/screens/dashboard_screen.dart';
import 'package:expense/features/expense/presentation/screens/expense_details_screen.dart';
import 'package:expense/features/expense/presentation/screens/expense_list_screen.dart';
import 'package:expense/features/insights/presentation/bloc/insights_bloc.dart';
import 'package:expense/features/insights/presentation/screens/insights_screen.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_bloc.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_state.dart';
import 'package:expense/features/receipt_scanner/presentation/screens/receipt_review_screen.dart';
import 'package:expense/features/receipt_scanner/presentation/screens/receipt_scanner_screen.dart';
import 'package:expense/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const AIExpenseTrackerApp());
}

class AIExpenseTrackerApp extends StatelessWidget {
  const AIExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ExpenseBloc>()),
        BlocProvider(create: (_) => sl<ReceiptScannerBloc>()),
        BlocProvider(create: (_) => sl<InsightsBloc>()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AppRoutes.splash:
              return MaterialPageRoute(builder: (_) => const SplashScreen());
            case AppRoutes.dashboard:
              return MaterialPageRoute(builder: (_) => const DashboardScreen());
            case AppRoutes.expenseList:
              return MaterialPageRoute(builder: (_) => const ExpenseListScreen());
            case AppRoutes.addExpense:
              return MaterialPageRoute(builder: (_) => const AddExpenseScreen());
            case AppRoutes.expenseDetails:
              final expense = settings.arguments! as Expense;
              return MaterialPageRoute(
                builder: (_) => ExpenseDetailsScreen(expense: expense),
              );
            case AppRoutes.receiptScanner:
              return MaterialPageRoute(
                builder: (_) => const ReceiptScannerScreen(),
              );
            case AppRoutes.receiptReview:
              final result = settings.arguments! as ReceiptSuccess;
              return MaterialPageRoute(
                builder: (_) => ReceiptReviewScreen(scanResult: result),
              );
            case AppRoutes.insights:
              final expenses = settings.arguments! as List<Expense>;
              return MaterialPageRoute(
                builder: (_) => InsightsScreen(expenses: expenses),
              );
            default:
              return MaterialPageRoute(builder: (_) => const SplashScreen());
          }
        },
      ),
    );
  }
}
