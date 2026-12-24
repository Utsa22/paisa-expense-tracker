
import 'package:flutter/material.dart';
import '../models/money_transaction.dart';
import '../services/smart_insights.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({
    super.key,
    required this.transactions,
    required this.monthlyBudget,
    required this.categoryBudgets,
  });

  final List<MoneyTransaction> transactions;
  final double monthlyBudget;
  final Map<String, double> categoryBudgets;

  @override
  Widget build(BuildContext context) {
    final insights = SmartInsights.generate(
      transactions: transactions,
      monthlyBudget: monthlyBudget,
      categoryBudgets: categoryBudgets,
    );

    final now = DateTime.now();

    final monthlyExpenses = transactions.where((item) =>
      !item.isIncome &&
      item.date.year == now.year &&
      item.date.month == now.month
    ).toList();

    final total = monthlyExpenses.fold<double>(
      0,
      (s, e) => s + e.amount,
    );

    final categories = <String, double>{};

    for (final item in monthlyExpenses) {
      categories.update(
        item.category,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }

    final ranked = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
      children: [
        const PageHeading(
          title: 'Smart insights',
          subtitle: 'A clearer picture of your spending',
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF172554),
            borderRadius: BorderRadius.circular(21),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFF67D5C1),
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Paisa smart summary',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                formatMoney(total),
                style: const TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Total expenses recorded this month',
                style: TextStyle(
                  color: Color(0xFFCBD4E5),
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 14),

              Text(
                '${monthlyExpenses.length} expense entries  •  ${ranked.length} categories used',
                style: const TextStyle(
                  color: Color(0xFFCBD4E5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const SectionHeading(title: 'Personalized observations'),

        const SizedBox(height: 10),

        ...insights.map(
          (insight) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _InsightItem(insight: insight),
          ),
        ),

        const SizedBox(height: 12),

        const SectionHeading(title: 'Category breakdown'),

        const SizedBox(height: 10),

        if (ranked.isEmpty) ...[
          const EmptyState(
            title: 'No spending data yet',
            message: 'Category analysis will appear after you record some expenses.',
          ),
        ] else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: ranked.map((entry) {
                  final percent =
                      total == 0 ? 0.0 : entry.value / total;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              categoryIcon(entry.key),
                              size: 16,
                              color: const Color(0xFF647089),
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF293653),
                                ),
                              ),
                            ),

                            Text(
                              formatMoney(entry.value),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF293653),
                              ),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              '${(percent * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF8992A4),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 7),

                        ProgressLine(
                          value: percent,
                          height: 7,
                          color: const Color(0xFF6474D9),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],

        const SizedBox(height: 10),

        const Text(
          'Note: These are offline, rule-based estimates from the transactions you enter. They are helpful indicators, not guaranteed predictions or financial advice.',
          style: TextStyle(
            fontSize: 10,
            height: 1.5,
            color: Color(0xFF8A93A5),
          ),
        ),
      ],
    );
  }
}

class _InsightItem extends StatelessWidget {
  const _InsightItem({required this.insight});

  final SmartInsight insight;

  @override
  Widget build(BuildContext context) {
    final isWarning = insight.kind == 'warning';
    final isPositive = insight.kind == 'positive';

    final color = isWarning
        ? const Color(0xFFBA751F)
        : isPositive
            ? const Color(0xFF0D9488)
            : const Color(0xFF6474D9);

    final bg = isWarning
        ? const Color(0xFFFFF6E9)
        : isPositive
            ? const Color(0xFFEAF7F5)
            : const Color(0xFFF0F1FF);

    final icon = isWarning
        ? Icons.warning_amber_rounded
        : isPositive
            ? Icons.check_circle_outline_rounded
            : Icons.lightbulb_outline_rounded;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: color,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  insight.message,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: Color(0xFF657189),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
