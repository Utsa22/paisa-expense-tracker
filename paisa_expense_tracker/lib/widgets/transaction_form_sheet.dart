import 'package:flutter/material.dart';
import '../models/money_transaction.dart';
import '../services/quick_entry_parser.dart';
import '../utils/formatters.dart';
import 'app_widgets.dart';

class TransactionFormSheet extends StatefulWidget {
  const TransactionFormSheet({super.key, this.initial, this.initialType = 'expense'});
  final MoneyTransaction? initial;
  final String initialType;

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _quickController = TextEditingController();

  late String _type;
  late String _category;
  late String _paymentMethod;
  late DateTime _date;
  String? _quickError;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final item = widget.initial;
    _type = item?.type ?? widget.initialType;
    _category = item?.category ?? 'Food';
    _paymentMethod = item?.paymentMethod ?? 'Cash';
    _date = item?.date ?? DateTime.now();
    _titleController.text = item?.title ?? '';
    _amountController.text = item == null ? '' : item.amount.toStringAsFixed(item.amount % 1 == 0 ? 0 : 2);
    _noteController.text = item?.note ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _quickController.dispose();
    super.dispose();
  }

  List<String> get _categories => _type == 'income' ? incomeCategories : expenseCategories;

  void _applyQuickEntry() {
    final result = QuickEntryParser.parse(_quickController.text);
    if (result == null) {
      setState(() => _quickError = 'Try a format like: Lunch 150');
      return;
    }
    setState(() {
      _type = 'expense';
      _titleController.text = result.title;
      _amountController.text = result.amount.toStringAsFixed(result.amount % 1 == 0 ? 0 : 2);
      _category = result.category;
      _quickError = null;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountController.text.trim().replaceAll(',', '.'));
    final transaction = MoneyTransaction(
      id: widget.initial?.id,
      title: _titleController.text.trim(),
      amount: amount,
      category: _category,
      type: _type,
      date: _date,
      note: _noteController.text.trim(),
      paymentMethod: _paymentMethod,
    );
    Navigator.of(context).pop(transaction);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(width: 38, height: 4,
                      decoration: BoxDecoration(color: const Color(0xFFD7DCE5), borderRadius: BorderRadius.circular(10))),
                ),
                const SizedBox(height: 18),
                Text(_isEditing ? 'Edit transaction' : 'Add transaction',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF172554))),
                const SizedBox(height: 16),
                if (!_isEditing) ...[
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(color: const Color(0xFFEAF7F5), borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.auto_awesome_rounded, color: Color(0xFF0D9488), size: 17),
                          SizedBox(width: 7),
                          Text('Quick add', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF126D67))),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: TextField(
                              controller: _quickController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _applyQuickEntry(),
                              decoration: const InputDecoration(
                                hintText: 'e.g. Lunch 150 or Bus 50',
                                isDense: true,
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(onPressed: _applyQuickEntry, child: const Text('Fill')),
                        ]),
                        if (_quickError != null) ...[
                          const SizedBox(height: 5),
                          Text(_quickError!, style: const TextStyle(color: Colors.red, fontSize: 11)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'expense', label: Text('Expense'), icon: Icon(Icons.arrow_upward_rounded)),
                    ButtonSegment(value: 'income', label: Text('Income'), icon: Icon(Icons.arrow_downward_rounded)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _type = selection.first;
                      _category = _categories.first;
                    });
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.edit_note_rounded)),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter a title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount (BDT)', prefixIcon: Icon(Icons.currency_exchange_rounded)),
                  validator: (value) {
                    final amount = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
                    if (amount == null || amount <= 0) return 'Enter an amount greater than zero';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('category-$_type'),
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_rounded)),
                  items: _categories.map((category) => DropdownMenuItem(value: category, child: Text(category))).toList(),
                  onChanged: (value) => setState(() => _category = value ?? _categories.first),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text(formatFullDate(_date)),
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (selected != null) setState(() => _date = selected);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _paymentMethod,
                      decoration: const InputDecoration(labelText: 'Payment'),
                      items: const ['Cash', 'Card', 'Mobile Banking', 'Bank Transfer', 'Other']
                          .map((method) => DropdownMenuItem(value: method, child: Text(method, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (value) => setState(() => _paymentMethod = value ?? 'Cash'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Note (optional)', prefixIcon: Icon(Icons.notes_rounded)),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(_isEditing ? 'Save changes' : 'Save transaction'),
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
