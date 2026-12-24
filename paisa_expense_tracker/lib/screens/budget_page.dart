import 'package:flutter/material.dart';
import '../models/money_transaction.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({
    super.key,
    required this.transactions,
    required this.monthlyBudget,
    required this.categoryBudgets,
    required this.onSetMonthlyBudget,
    required this.onSetCategoryBudget,
  });

  final List<MoneyTransaction> transactions;
  final double monthlyBudget;
  final Map<String, double> categoryBudgets;
  final VoidCallback onSetMonthlyBudget;
  final ValueChanged<String> onSetCategoryBudget;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthExpenses = transactions.where((item) => !item.isIncome &&
      item.date.year == now.year && item.date.month == now.month).toList();
    final totalSpent = monthExpenses.fold<double>(0, (sum, item) => sum + item.amount);
    final categories = <String, double>{};
    for (final item in monthExpenses) {
      categories.update(item.category, (value) => value + item.amount, ifAbsent: () => item.amount);
    }
    final totalRatio = monthlyBudget <= 0 ? 0.0 : totalSpent / monthlyBudget;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
      children: [
        PageHeading(
          title: 'Budgets',
          subtitle: 'Keep your spending on track',
          trailing: IconButton.filledTonal(onPressed: onSetMonthlyBudget, icon: const Icon(Icons.edit_rounded)),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF172554),
            borderRadius: BorderRadius.circular(21),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Monthly budget', style: TextStyle(color: Color(0xFFC8D2E4), fontSize: 12)),
            const SizedBox(height: 7),
            Text(monthlyBudget > 0 ? formatMoney(monthlyBudget) : 'Not set',
              style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900)),
            const SizedBox(height: 15),
            Row(children: [
              Expanded(child: Text('Spent  ${formatMoney(totalSpent)}', style: const TextStyle(color: Color(0xFFD2DCEC), fontSize: 11))),
              Text(monthlyBudget > 0 ? '${(totalRatio * 100).round()}%' : 'Set a limit',
                style: const TextStyle(color: Color(0xFF67D5C1), fontWeight: FontWeight.w800, fontSize: 11)),
            ]),
            const SizedBox(height: 8),
            ProgressLine(value: totalRatio, color: const Color(0xFF67D5C1), height: 9),
            const SizedBox(height: 9),
            Text(
              monthlyBudget <= 0 ? 'Add a monthly limit to get budget alerts.' : totalSpent <= monthlyBudget
                ? '${formatMoney(monthlyBudget - totalSpent)} remaining'
                : '${formatMoney(totalSpent - monthlyBudget)} above your limit',
              style: const TextStyle(color: Color(0xFFC8D2E4), fontSize: 11),
            ),
          ]),
        ),
        const SizedBox(height: 21),
        const SectionHeading(title: 'Category budgets'),
        const SizedBox(height: 7),
        const Text('Tap a category to set or update its monthly limit.', style: TextStyle(fontSize: 11, color: Color(0xFF8992A4))),
        const SizedBox(height: 12),
        ...expenseCategories.map((category) {
          final spent = categories[category] ?? 0;
          final limit = categoryBudgets[category] ?? 0;
          final ratio = limit <= 0 ? 0.0 : spent / limit;
          final color = ratio >= 1 ? const Color(0xFFE16B6B) : ratio >= .8 ? const Color(0xFFE5A044) : const Color(0xFF0D9488);
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Card(
              child: InkWell(
                onTap: () => onSetCategoryBudget(category),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(children: [
                    Row(children: [
                      Container(width: 38, height: 38,
                        decoration: BoxDecoration(color: categoryTint(category), borderRadius: BorderRadius.circular(12)),
                        child: Icon(categoryIcon(category), color: const Color(0xFF485775), size: 18)),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(category, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF293653))),
                        const SizedBox(height: 3),
                        Text(limit <= 0 ? 'No limit set' : '${formatMoney(spent)} of ${formatMoney(limit)}',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF8992A4))),
                      ])),
                      if (limit > 0) Text('${(ratio * 100).round()}%', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11)),
                      const SizedBox(width: 5),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
                    ]),
                    if (limit > 0) ...[
                      const SizedBox(height: 11),
                      ProgressLine(value: ratio, color: color, height: 7),
                    ],
                  ]),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
