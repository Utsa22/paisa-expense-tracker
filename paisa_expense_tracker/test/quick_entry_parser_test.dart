import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_expense_tracker/services/quick_entry_parser.dart';

void main() {
  group('QuickEntryParser', () {
    test('parses title and amount and suggests a category', () {
      final result = QuickEntryParser.parse('Lunch 150');
      expect(result, isNotNull);
      expect(result!.title, 'Lunch');
      expect(result.amount, 150);
      expect(result.category, 'Food');
    });

    test('recognizes transport entries', () {
      final result = QuickEntryParser.parse('Bus fare 50');
      expect(result, isNotNull);
      expect(result!.category, 'Transport');
      expect(result.amount, 50);
    });

    test('rejects text without a valid trailing amount', () {
      expect(QuickEntryParser.parse('Lunch'), isNull);
      expect(QuickEntryParser.parse('Lunch 0'), isNull);
    });
  });
}
