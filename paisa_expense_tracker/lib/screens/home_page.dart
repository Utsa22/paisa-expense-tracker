import 'package:flutter/material.dart';
import '../models/money_transaction.dart';
import '../services/smart_insights.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.transactions,
    required this.monthlyBudget,
    required this.insights,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onSeeAll,
    required this.onOpenInsights,
  });

  final List<MoneyTransaction> transactions;
  final double monthlyBudget;
  final List<SmartInsight> insights;
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenInsights;

  List<MoneyTransaction> get _thisMonth => transactions.where((item) {
        final now = DateTime.now();
        return item.date.year == now.year && item.date.month == now.month;
      }).toList();

  double get _income => _thisMonth.where((e) => e.isIncome).fold(0, (s, e) => s + e.amount);
  double get _expense => _thisMonth.where((e) => !e.isIncome).fold(0, (s, e) => s + e.amount);
  double get _balance {
    final income = transactions.where((e) => e.isIncome).fold<double>(0, (s, e) => s + e.amount);
    final expense = transactions.where((e) => !e.isIncome).fold<double>(0, (s, e) => s + e.amount);
    return income - expense;
  }

  @override
  Widget build(BuildContext context) {
    final recent = transactions.take(4).toList();
    final firstInsight = insights.isEmpty ? null : insights.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Good day 👋', style: TextStyle(color: Color(0xFF7D879A), fontSize: 13)),
                const SizedBox(height: 3),
                const Text('Welcome to Paisa', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF172554))),
                const SizedBox(height: 3),
                Text(formatMonth(DateTime.now()), style: const TextStyle(fontSize: 12, color: Color(0xFF8791A3))),
              ]),
            ),
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(color: const Color(0xFFE2F4F1), borderRadius: BorderRadius.circular(15)),
              child: const Center(child: Text('P', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0D9488)))),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _BalanceCard(balance: _balance, income: _income, expense: _expense),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _QuickAction(
            title: 'Add expense', subtitle: 'Record spending', icon: Icons.add_circle_rounded,
            color: const Color(0xFFFFEFE7), iconColor: const Color(0xFFDF7942), onTap: onAddExpense,
          )),
          const SizedBox(width: 12),
          Expanded(child: _QuickAction(
            title: 'Add income', subtitle: 'Record earnings', icon: Icons.south_west_rounded,
            color: const Color(0xFFE4F6F1), iconColor: const Color(0xFF0D9488), onTap: onAddIncome,
          )),
        ]),
        const SizedBox(height: 22),
        SectionHeading(title: 'This month', trailing: TextButton(onPressed: onOpenInsights, child: const Text('Insights'))),
        const SizedBox(height: 10),
        _MonthlyBudgetCard(spent: _expense, budget: monthlyBudget),
        const SizedBox(height: 20),
        SectionHeading(title: 'Spending this week'),
        const SizedBox(height: 10),
        _WeeklyChart(transactions: transactions),
        const SizedBox(height: 20),
        if (firstInsight != null) ...[
          SectionHeading(title: 'Smart insight', trailing: TextButton(onPressed: onOpenInsights, child: const Text('See all'))),
          const SizedBox(height: 10),
          _InsightCard(insight: firstInsight),
          const SizedBox(height: 20),
        ],
        SectionHeading(title: 'Recent transactions', trailing: TextButton(onPressed: onSeeAll, child: const Text('View all'))),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          const EmptyState(
            title: 'No transactions yet',
            message: 'Start by adding your first income or expense. Your money summary will appear here.',
          )
        else
          ...recent.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TransactionTile(transaction: item),
              )),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.income, required this.expense});
  final double balance;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF172554), Color(0xFF263D72)],
        ),
        boxShadow: const [BoxShadow(color: Color(0x22172554), blurRadius: 20, offset: Offset(0, 9))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Total balance', style: TextStyle(color: Color(0xFFD2D9E9), fontSize: 13)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
            child: const Text('BDT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 7),
        Text(formatMoney(balance), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: .2)),
        const SizedBox(height: 20),
        const Divider(color: Color(0x445A6C93), height: 1),
        const SizedBox(height: 15),
        Row(children: [
          Expanded(child: _BalanceMetric(label: 'Income this month', amount: income, icon: Icons.south_west_rounded)),
          Container(width: 1, height: 36, color: const Color(0x445A6C93)),
          const SizedBox(width: 16),
          Expanded(child: _BalanceMetric(label: 'Expenses this month', amount: expense, icon: Icons.north_east_rounded)),
        ]),
      ]),
    );
  }
}

class _BalanceMetric extends StatelessWidget {
  const _BalanceMetric({required this.label, required this.amount, required this.icon});
  final String label;
  final double amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: const Color(0xFF67D5C1), size: 17),
      const SizedBox(width: 7),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFFBFC9DD))),
        const SizedBox(height: 3),
        Text(formatMoney(amount), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      ])),
    ]);
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.title, required this.subtitle, required this.icon, required this.color, required this.iconColor, required this.onTap});
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8ECF3))),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: iconColor, size: 20)),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF22304F))),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: Color(0xFF8992A4))),
          ])),
        ]),
      ),
    );
  }
}

class _MonthlyBudgetCard extends StatelessWidget {
  const _MonthlyBudgetCard({required this.spent, required this.budget});
  final double spent;
  final double budget;

  @override
  Widget build(BuildContext context) {
    final ratio = budget <= 0 ? 0.0 : spent / budget;
    final remaining = budget - spent;
    final color = ratio >= 1 ? const Color(0xFFE16B6B) : ratio >= .8 ? const Color(0xFFE5A044) : const Color(0xFF0D9488);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('Monthly spending', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF647089)))),
            Text(budget <= 0 ? 'No budget set' : '${(ratio * 100).round()}% used', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(formatMoney(spent), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF172554))),
            const Spacer(),
            if (budget > 0) Text('of ${formatMoney(budget)}', style: const TextStyle(fontSize: 11, color: Color(0xFF8992A4))),
          ]),
          const SizedBox(height: 11),
          ProgressLine(value: ratio, color: color, height: 9),
          const SizedBox(height: 9),
          Text(
            budget <= 0 ? 'Set a monthly budget from the Budget tab to track your limit.' : remaining >= 0 ? '${formatMoney(remaining)} left in your budget' : '${formatMoney(remaining.abs())} over your budget',
            style: const TextStyle(fontSize: 11, color: Color(0xFF8992A4)),
          ),
        ]),
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.transactions});
  final List<MoneyTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(7, (index) => DateTime(today.year, today.month, today.day - 6 + index));
    final values = days.map((day) => transactions.where((item) =>
      !item.isIncome && item.date.year == day.year && item.date.month == day.month && item.date.day == day.day
    ).fold<double>(0, (sum, item) => sum + item.amount)).toList();
    final maxValue = values.fold<double>(0, (a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(7, (index) {
            final value = values[index];
            final barHeight = maxValue == 0 ? 5.0 : (value / maxValue * 88).clamp(5.0, 88.0).toDouble();
            final isToday = index == 6;
            return Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(value == 0 ? '' : formatMoney(value), maxLines: 1, overflow: TextOverflow.clip,
                  style: const TextStyle(fontSize: 8, color: Color(0xFF9AA2B2))),
              const SizedBox(height: 6),
              Container(height: 92, alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 19,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: isToday ? const Color(0xFF0D9488) : const Color(0xFFB9E5DE),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][days[index].weekday - 1],
                style: TextStyle(fontSize: 10, fontWeight: isToday ? FontWeight.w900 : FontWeight.w500,
                  color: isToday ? const Color(0xFF0D9488) : const Color(0xFF929BAD))),
            ]));
          }),
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});
  final SmartInsight insight;

  @override
  Widget build(BuildContext context) {
    final isWarning = insight.kind == 'warning';
    final iconColor = isWarning ? const Color(0xFFB56A1A) : const Color(0xFF0D9488);
    final bg = isWarning ? const Color(0xFFFFF5E8) : const Color(0xFFEAF7F5);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(17)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(isWarning ? Icons.lightbulb_rounded : Icons.auto_awesome_rounded, color: iconColor, size: 22),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(insight.title, style: TextStyle(fontWeight: FontWeight.w800, color: iconColor, fontSize: 13)),
          const SizedBox(height: 5),
          Text(insight.message, style: const TextStyle(fontSize: 11, height: 1.5, color: Color(0xFF68748A))),
        ])),
      ]),
    );
  }
}
