import 'finance_entry.dart';

const maxRupiah = 999999999999;

enum EntryMode {
  expense('Keluar'), income('Masuk'), transfer('Transfer');
  const EntryMode(this.label);
  final String label;
}

class TransactionDraft {
  const TransactionDraft({required this.mode, required this.amount,
    required this.title, required this.category, required this.wallet,
    required this.date, this.target, this.id});
  final EntryMode mode;
  final int amount;
  final String title, category, wallet;
  final DateTime date;
  final String? target, id;
  double get signedAmount => mode == EntryMode.income ? amount.toDouble() : -amount.toDouble();
}

/// Restricted calculator: positive whole-number operands, four operators,
/// ordinary arithmetic precedence, one final rounding to whole rupiah.
/// An incomplete or invalid expression has no payable amount.
int? calculateRupiah(String input) {
  final expression = input.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
  if (expression.length > 64 ||
      !RegExp(r'^[0-9]{1,12}([+*/-][0-9]{1,12})*$').hasMatch(expression)) {
    return null;
  }
  final parts = RegExp(r'[0-9]+|[+*/-]').allMatches(expression).map((m) => m.group(0)!).toList();
  double term = double.parse(parts.first);
  double sum = 0;
  for (int i = 1; i < parts.length; i += 2) {
    final op = parts[i];
    final value = double.parse(parts[i + 1]);
    switch (op) {
      case '*': term *= value;
      case '/':
        if (value == 0) return null;
        term /= value;
      case '+': sum += term; term = value;
      case '-': sum += term; term = -value;
    }
    if (!sum.isFinite || !term.isFinite || sum.abs() > maxRupiah || term.abs() > maxRupiah) {
      return null;
    }
  }
  final result = sum + term;
  if (!result.isFinite || result <= 0 || result > maxRupiah) return null;
  final rounded = result.round();
  return rounded > 0 ? rounded : null;
}

List<String> recentCategories(Iterable<FinanceEntry> entries, EntryMode mode, {
  required String wallet, required DateTime now, int limit = 3,
}) {
  if (mode == EntryMode.transfer || limit <= 0) return [];
  final todayEnd = DateTime(now.year, now.month, now.day + 1);
  final rows = entries.where((e) =>
    (mode == EntryMode.income ? e.isIncome : e.isExpense) &&
    e.date.isBefore(todayEnd) && e.category.trim().isNotEmpty).toList()
    ..sort((a, b) {
      final aMatch = a.wallet == wallet, bMatch = b.wallet == wallet;
      if (aMatch != bMatch) return aMatch ? -1 : 1;
      return b.date.compareTo(a.date);
    });
  return rows.map((e) => e.category.trim()).toSet().take(limit).toList();
}

List<String> entryCategories(EntryMode mode) => switch (mode) {
  EntryMode.income => ['Gaji', 'Freelance', 'Hadiah', 'Lainnya'],
  EntryMode.expense => ['Makanan', 'Transportasi', 'Belanja', 'Tagihan',
    'Hiburan', 'Kesehatan', 'Lainnya'],
  EntryMode.transfer => ['Transfer'],
};
