import 'package:expense/core/constants/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app constants match interview requirements', () {
    expect(AppConstants.appName, 'AI Expense Tracker');
    expect(AppConstants.categories, contains('Food'));
    expect(AppConstants.categories.length, 6);
  });
}
