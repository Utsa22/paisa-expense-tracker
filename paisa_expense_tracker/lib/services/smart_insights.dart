import '../models/money_transaction.dart';

class SmartInsight {
  const SmartInsight({
    required this.title,
    required this.message,
    required this.kind,
  });

  final String title;
  final String message;
  final String kind; // tip, warning, positive
}

class SmartInsights {
  static List<SmartInsight> generate({
    required List<MoneyTransaction> transactions,
    required double monthlyBudget,
    required Map<String, double> categoryBudgets,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final monthItems = transactions.where((item) =>
        item.type == 'expense' &&
        item.date.year == today.year &&
        item.date.month == today.month).toList();
    final totalSpent = monthItems.fold<double>(0, (sum, item) => sum + item.amount);
    final insights = <SmartInsight>[];

    if (monthItems.isEmpty) {
      return const [
        SmartInsight(
          title: 'Your smart insights are ready',
          message: 'Add a few expenses and Paisa will highlight spending patterns, budget risks and savings opportunities.',
          kind: 'tip',
        ),
      ];
    }

    final byCategory = <String, double>{};
    for (final item in monthItems) {
      byCategory.update(item.category, (value) => value + item.amount,
          ifAbsent: () => item.amount);
    }
    final ranked = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = ranked.first;

    if (monthlyBudget > 0) {
      final ratio = totalSpent / monthlyBudget;
      if (ratio >= 1) {
        insights.add(SmartInsight(
          title: 'Monthly budget exceeded',
          message: 'You have spent ${_percent(ratio)} of your ৳${_whole(monthlyBudget)} budget. Review flexible expenses for the rest of the month.',
          kind: 'warning',
        ));
      } else if (ratio >= 0.8) {
        insights.add(SmartInsight(
          title: 'Budget getting tight',
          message: 'You have used ${_percent(ratio)} of your monthly budget. Consider slowing down non-essential spending.',
          kind: 'warning',
        ));
      }

      final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
      final elapsedDays = today.day.clamp(1, daysInMonth).toDouble();
      final forecast = totalSpent / elapsedDays * daysInMonth;
      if (forecast > monthlyBudget && ratio < 1) {
        insights.add(SmartInsight(
          title: 'Month-end spending estimate',
          message: 'At the current pace, spending may reach about ৳${_whole(forecast)} by month-end, above your budget.',
          kind: 'warning',
        ));
      } else if (forecast <= monthlyBudget) {
        insights.add(SmartInsight(
          title: 'Budget pace looks manageable',
          message: 'At the current pace, estimated monthly spending is about ৳${_whole(forecast)}.',
          kind: 'positive',
        ));
      }
    }

    final share = totalSpent == 0 ? 0.0 : top.value / totalSpent;
    insights.add(SmartInsight(
      title: '${top.key} is your top category',
      message: '${_percent(share)} of this month’s recorded expenses went to ${top.key.toLowerCase()}. A 10% reduction here could save around ৳${_whole(top.value * 0.1)}.',
      kind: 'tip',
    ));

    for (final entry in categoryBudgets.entries) {
      final limit = entry.value;
      if (limit <= 0) continue;
      final spent = byCategory[entry.key] ?? 0;
      if (spent >= limit) {
        insights.add(SmartInsight(
          title: '${entry.key} limit reached',
          message: 'You have spent ৳${_whole(spent)} against a ৳${_whole(limit)} ${entry.key.toLowerCase()} limit.',
          kind: 'warning',
        ));
        break;
      }
    }

    if (monthItems.length >= 4) {
      final sorted = monthItems.map((item) => item.amount).toList()..sort();
      final median = sorted[sorted.length ~/ 2];
      final largest = monthItems.reduce((a, b) => a.amount > b.amount ? a : b);
      if (median > 0 && largest.amount >= median * 2.5) {
        insights.add(SmartInsight(
          title: 'Unusually large transaction',
          message: '${largest.title} (৳${_whole(largest.amount)}) is much larger than your typical recorded expense. Check that it is categorized correctly.',
          kind: 'tip',
        ));
      }
    }

    return insights.take(5).toList();
  }

  static String _whole(double value) => value.round().toString();
  static String _percent(double value) => '${(value * 100).round()}%';
}
