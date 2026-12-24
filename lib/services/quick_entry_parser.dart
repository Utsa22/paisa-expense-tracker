class QuickEntryResult {
  const QuickEntryResult({
    required this.title,
    required this.amount,
    required this.category,
  });

  final String title;
  final double amount;
  final String category;
}

class QuickEntryParser {
  static final RegExp _amountAtEnd = RegExp(r'(\d+(?:[.,]\d{1,2})?)\s*$');

  static QuickEntryResult? parse(String input) {
    final text = input.trim();
    final match = _amountAtEnd.firstMatch(text);
    if (match == null) return null;

    final amountText = match.group(1)!.replaceAll(',', '.');
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) return null;

    final title = text.substring(0, match.start).trim();
    if (title.isEmpty) return null;

    return QuickEntryResult(
      title: title,
      amount: amount,
      category: suggestCategory(title),
    );
  }

  static String suggestCategory(String description) {
    final value = description.toLowerCase();
    if (_containsAny(value, [
      'food', 'lunch', 'dinner', 'breakfast', 'restaurant', 'coffee', 'tea',
      'grocery', 'snack', 'খাবার', 'বাজার', 'নাস্তা', 'রেস্টুরেন্ট',
    ])) return 'Food';
    if (_containsAny(value, [
      'bus', 'uber', 'taxi', 'rickshaw', 'fuel', 'petrol', 'transport',
      'ride', 'বাস', 'রিকশা', 'ভাড়া', 'যাতায়াত',
    ])) return 'Transport';
    if (_containsAny(value, [
      'shopping', 'shirt', 'shoe', 'clothes', 'dress', 'market', 'কেনাকাটা',
    ])) return 'Shopping';
    if (_containsAny(value, [
      'bill', 'electric', 'electricity', 'internet', 'gas', 'mobile', 'utility',
      'বিদ্যুৎ', 'গ্যাস', 'ইন্টারনেট',
    ])) return 'Bills';
    if (_containsAny(value, [
      'doctor', 'medicine', 'pharmacy', 'hospital', 'health', 'ঔষধ', 'ওষুধ',
      'ডাক্তার', 'হাসপাতাল',
    ])) return 'Health';
    if (_containsAny(value, [
      'book', 'course', 'tuition', 'school', 'college', 'education',
      'বই', 'কোর্স', 'শিক্ষা',
    ])) return 'Education';
    if (_containsAny(value, [
      'movie', 'cinema', 'game', 'netflix', 'concert', 'entertainment',
    ])) return 'Entertainment';
    if (_containsAny(value, ['flight', 'hotel', 'tour', 'travel', 'trip', 'ভ্রমণ'])) {
      return 'Travel';
    }
    return 'Other';
  }

  static bool _containsAny(String source, List<String> words) {
    return words.any(source.contains);
  }
}
