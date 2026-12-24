import 'package:flutter/material.dart';
import '../models/money_transaction.dart';
import '../utils/formatters.dart';

const List<String> expenseCategories = [
  'Food', 'Transport', 'Shopping', 'Bills', 'Health', 'Education',
  'Entertainment', 'Travel', 'Other',
];
const List<String> incomeCategories = [
  'Salary', 'Freelance', 'Business', 'Investment', 'Gift', 'Other',
];

IconData categoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'food': return Icons.restaurant_rounded;
    case 'transport': return Icons.directions_bus_rounded;
    case 'shopping': return Icons.shopping_bag_rounded;
    case 'bills': return Icons.receipt_long_rounded;
    case 'health': return Icons.medical_services_rounded;
    case 'education': return Icons.school_rounded;
    case 'entertainment': return Icons.movie_rounded;
    case 'travel': return Icons.flight_takeoff_rounded;
    case 'salary': return Icons.account_balance_wallet_rounded;
    case 'freelance': return Icons.laptop_mac_rounded;
    case 'business': return Icons.storefront_rounded;
    case 'investment': return Icons.trending_up_rounded;
    case 'gift': return Icons.card_giftcard_rounded;
    default: return Icons.category_rounded;
  }
}

Color categoryTint(String category) {
  switch (category.toLowerCase()) {
    case 'food': return const Color(0xFFFFF0E7);
    case 'transport': return const Color(0xFFE8F1FF);
    case 'shopping': return const Color(0xFFF2EAFF);
    case 'bills': return const Color(0xFFFFF5DB);
    case 'health': return const Color(0xFFFFE9ED);
    case 'education': return const Color(0xFFE5F6F4);
    case 'entertainment': return const Color(0xFFEDEEFF);
    case 'travel': return const Color(0xFFE6F2FF);
    default: return const Color(0xFFEEF1F6);
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF172554))),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: const TextStyle(color: Color(0xFF7B8498), fontSize: 13)),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF172554)))),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final MoneyTransaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final tint = categoryTint(transaction.category);
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(14)),
          child: Icon(categoryIcon(transaction.category), color: const Color(0xFF34466C), size: 21),
        ),
        title: Text(transaction.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1C2948))),
        subtitle: Text('${transaction.category}  •  ${formatShortDate(transaction.date)}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF858EA1))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${transaction.isIncome ? '+' : '−'}${formatMoney(transaction.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: transaction.isIncome ? const Color(0xFF0D9488) : const Color(0xFF263452),
              ),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                iconSize: 20,
                onSelected: (value) {
                  if (value == 'edit') onEdit?.call();
                  if (value == 'delete') onDelete?.call();
                },
                itemBuilder: (context) => [
                  if (onEdit != null) const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  if (onDelete != null) const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message, this.icon = Icons.receipt_long_rounded});
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 22),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(color: Color(0xFFE7F5F3), shape: BoxShape.circle),
            child: Icon(icon, color: const Color(0xFF0D9488), size: 30),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF172554))),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF7B8498))),
        ],
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, this.color = const Color(0xFF0D9488), this.height = 8});
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1).toDouble(),
        minHeight: height,
        backgroundColor: const Color(0xFFEDF0F5),
        color: color,
      ),
    );
  }
}
