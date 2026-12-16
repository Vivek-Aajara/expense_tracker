import 'package:expense_tracker/providers/expense_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('the monthly budget survives reopening the app', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ExpenseProvider();
    await first.setMonthlyBudget(12500.50);
    final reopened = ExpenseProvider();
    await Future<void>.delayed(Duration.zero);
    expect(reopened.monthlyBudget, 12500.50);
    await reopened.setMonthlyBudget(-10);
    expect(reopened.monthlyBudget, 0);
    expect(
        (await SharedPreferences.getInstance())
            .getDouble('user_monthly_budget'),
        0);
    first.dispose();
    reopened.dispose();
  });
}
