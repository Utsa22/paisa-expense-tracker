import 'package:flutter/material.dart';
import '../models/money_transaction.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({
    super.key,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
    required this.onExport,
  });

  final List<MoneyTransaction> transactions;
  final ValueChanged<MoneyTransaction> onEdit;
  final ValueChanged<MoneyTransaction> onDelete;
  final VoidCallback onExport;

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _searchController = TextEditingController();
  String _filter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filtered = widget.transactions.where((item) {
      final matchesType = _filter == 'all' || item.type == _filter;
      final matchesQuery = item.title.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) || item.note.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
      children: [
        PageHeading(
          title: 'Transactions',
          subtitle: '${widget.transactions.length} recorded transactions',
          trailing: IconButton.filledTonal(
            onPressed: widget.onExport,
            tooltip: 'Export CSV',
            icon: const Icon(Icons.file_download_outlined),
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search title, category or note',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'all', label: Text('All')),
            ButtonSegment(value: 'income', label: Text('Income')),
            ButtonSegment(value: 'expense', label: Text('Expense')),
          ],
          selected: {_filter},
          onSelectionChanged: (selection) => setState(() => _filter = selection.first),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const EmptyState(
            title: 'Nothing found',
            message: 'No transaction matches this filter. Try another search or add a transaction.',
            icon: Icons.search_off_rounded,
          )
        else ...[
          _TransactionSummary(transactions: filtered),
          const SizedBox(height: 14),
          ...filtered.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TransactionTile(
                  transaction: item,
                  onEdit: () => widget.onEdit(item),
                  onDelete: () => widget.onDelete(item),
                ),
              )),
        ],
      ],
    );
  }
}

class _TransactionSummary extends StatelessWidget {
  const _TransactionSummary({required this.transactions});
  final List<MoneyTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final income = transactions.where((e) => e.isIncome).fold<double>(0, (s, e) => s + e.amount);
    final expense = transactions.where((e) => !e.isIncome).fold<double>(0, (s, e) => s + e.amount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Income', style: TextStyle(fontSize: 11, color: Color(0xFF8992A4))),
            const SizedBox(height: 4),
            Text(formatMoney(income), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0D9488), fontSize: 15)),
          ])),
          Container(width: 1, height: 36, color: const Color(0xFFE8ECF3)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Expense', style: TextStyle(fontSize: 11, color: Color(0xFF8992A4))),
            const SizedBox(height: 4),
            Text(formatMoney(expense), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF263452), fontSize: 15)),
          ])),
        ]),
      ),
    );
  }
}
