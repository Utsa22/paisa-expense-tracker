import 'dart:convert';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_database.dart';
import '../models/money_transaction.dart';
import '../services/smart_insights.dart';
import '../widgets/transaction_form_sheet.dart';
import 'activity_page.dart';
import 'budget_page.dart';
import 'home_page.dart';
import 'insights_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _db = AppDatabase.instance;
  List<MoneyTransaction> _transactions = [];
  double _monthlyBudget = 0;
  Map<String, double> _categoryBudgets = {};
  bool _loading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _db.getTransactions(),
        _db.getSetting('monthly_budget'),
        _db.getSetting('category_budgets'),
      ]);
      final budgetRaw = results[1] as String?;
      final categoryRaw = results[2] as String?;
      final decodedCategories = categoryRaw == null
          ? <String, dynamic>{}
          : jsonDecode(categoryRaw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _transactions = results[0] as List<MoneyTransaction>;
        _monthlyBudget = double.tryParse(budgetRaw ?? '') ?? 0;
        _categoryBudgets = decodedCategories.map((key, value) => MapEntry(key, (value as num).toDouble()));
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('Could not load local data: $error');
    }
  }

  Future<void> _refreshTransactions() async {
    final items = await _db.getTransactions();
    if (mounted) setState(() => _transactions = items);
  }

  Future<void> _openTransactionForm({MoneyTransaction? initial, String initialType = 'expense'}) async {
    final result = await showModalBottomSheet<MoneyTransaction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      useSafeArea: true,
      builder: (_) => TransactionFormSheet(initial: initial, initialType: initialType),
    );
    if (result == null) return;
    if (initial == null) {
      await _db.insertTransaction(result);
      _showMessage('Transaction added');
    } else {
      await _db.updateTransaction(result);
      _showMessage('Transaction updated');
    }
    await _refreshTransactions();
  }

  Future<void> _deleteTransaction(MoneyTransaction item) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text('“${item.title}” will be permanently removed from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton.tonal(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (shouldDelete == true && item.id != null) {
      await _db.deleteTransaction(item.id!);
      await _refreshTransactions();
      _showMessage('Transaction deleted');
    }
  }

  Future<void> _setMonthlyBudget() async {
    final controller = TextEditingController(text: _monthlyBudget > 0 ? _monthlyBudget.toStringAsFixed(0) : '');
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Budget amount (BDT)', prefixText: '৳ '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final amount = double.tryParse(controller.text.trim().replaceAll(',', '.'));
            Navigator.pop(context, amount != null && amount > 0 ? amount : 0.0);
          }, child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    await _db.setSetting('monthly_budget', value.toString());
    if (mounted) setState(() => _monthlyBudget = value);
    _showMessage(value == 0 ? 'Monthly budget cleared' : 'Monthly budget saved');
  }

  Future<void> _setCategoryBudget(String category) async {
    final controller = TextEditingController(
      text: (_categoryBudgets[category] ?? 0) > 0 ? _categoryBudgets[category]!.toStringAsFixed(0) : '',
    );
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$category limit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Monthly limit (BDT)', prefixText: '৳ '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final amount = double.tryParse(controller.text.trim().replaceAll(',', '.'));
            Navigator.pop(context, amount != null && amount > 0 ? amount : 0.0);
          }, child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    final updated = Map<String, double>.from(_categoryBudgets);
    if (value == 0) {
      updated.remove(category);
    } else {
      updated[category] = value;
    }
    await _db.setSetting('category_budgets', jsonEncode(updated));
    if (mounted) setState(() => _categoryBudgets = updated);
    _showMessage(value == 0 ? '$category limit cleared' : '$category limit saved');
  }

  Future<void> _exportCsv() async {
    if (_transactions.isEmpty) {
      _showMessage('There are no transactions to export yet');
      return;
    }
    try {
      final rows = <List<String>>[
        ['Date', 'Type', 'Title', 'Category', 'Amount (BDT)', 'Payment method', 'Note'],
        ..._transactions.map((item) => [
          item.date.toIso8601String(),
          item.type,
          item.title,
          item.category,
          item.amount.toStringAsFixed(2),
          item.paymentMethod,
          item.note,
        ]),
      ];
      String escape(String value) => '"${value.replaceAll('"', '""')}"';
      final csv = rows.map((row) => row.map(escape).join(',')).join('\r\n');
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/paisa_transactions.csv');
      await file.writeAsString('\uFEFF$csv', flush: true);
      await SharePlus.instance.share(ShareParams(
        title: 'Paisa transactions.csv',
        subject: 'Paisa expense report',
        files: [XFile(file.path, mimeType: 'text/csv')],
      ));
    } catch (error) {
      _showMessage('CSV export failed: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }

  List<SmartInsight> get _insights => SmartInsights.generate(
        transactions: _transactions,
        monthlyBudget: _monthlyBudget,
        categoryBudgets: _categoryBudgets,
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = [
      HomePage(
        transactions: _transactions,
        monthlyBudget: _monthlyBudget,
        insights: _insights,
        onAddExpense: () => _openTransactionForm(),
        onAddIncome: () => _openTransactionForm(initialType: 'income'),
        onSeeAll: () => setState(() => _selectedIndex = 1),
        onOpenInsights: () => setState(() => _selectedIndex = 2),
      ),
      ActivityPage(
        transactions: _transactions,
        onEdit: (item) => _openTransactionForm(initial: item),
        onDelete: _deleteTransaction,
        onExport: _exportCsv,
      ),
      InsightsPage(
        transactions: _transactions,
        monthlyBudget: _monthlyBudget,
        categoryBudgets: _categoryBudgets,
      ),
      BudgetPage(
        transactions: _transactions,
        monthlyBudget: _monthlyBudget,
        categoryBudgets: _categoryBudgets,
        onSetMonthlyBudget: _setMonthlyBudget,
        onSetCategoryBudget: _setCategoryBudget,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTransactionForm(),
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add new'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome_rounded), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.pie_chart_outline_rounded), selectedIcon: Icon(Icons.pie_chart_rounded), label: 'Budget'),
        ],
      ),
    );
  }
}
