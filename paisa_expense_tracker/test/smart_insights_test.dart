import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_expense_tracker/models/money_transaction.dart';
import 'package:paisa_expense_tracker/services/smart_insights.dart';

void main() {
  test('generates budget warning and top category insight', () {
    final now = DateTime(2026, 12, 20);
    final transactions = [
      MoneyTransaction(title: 'Lunch', amount: 500, category: 'Food', type: 'expense', date: now),
      MoneyTransaction(title: 'Dinner', amount: 700, category: 'Food', type: 'expense', date: now),
      MoneyTransaction(title: 'Bus', amount: 100, category: 'Transport', type: 'expense', date: now),
    ];

    final insights = SmartInsights.generate(
      transactions: transactions,
      monthlyBudget: 1000,
      categoryBudgets: const {},
      now: now,
    );

    expect(insights.any((item) => item.title == 'Monthly budget exceeded'), isTrue);
    expect(insights.any((item) => item.title == 'Food is your top category'), isTrue);
  });
}
