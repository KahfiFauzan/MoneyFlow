import 'finance_entry.dart';

class FinanceSummary {
  FinanceSummary(Iterable<FinanceEntry> entries, {DateTime? now})
      : entries = List.unmodifiable(entries), now = now ?? DateTime.now();
  final List<FinanceEntry> entries;
  final DateTime now;
  DateTime get monthStart => DateTime(now.year, now.month);
  DateTime get todayEnd => DateTime(now.year, now.month, now.day + 1);
  List<FinanceEntry> between(DateTime start, DateTime end) => entries
      .where((e) => !e.date.isBefore(start) && e.date.isBefore(end)).toList();
  List<FinanceEntry> get current => between(monthStart, todayEnd);
  double income(Iterable<FinanceEntry> rows) =>
      rows.where((e) => e.isIncome).fold(0.0, (sum, e) => sum + e.amount);
  double expense(Iterable<FinanceEntry> rows) =>
      rows.where((e) => e.isExpense).fold(0.0, (sum, e) => sum - e.amount);
  double get balance => entries.fold(0.0, (sum, e) => sum + e.amount);
  double get monthIncome => income(current);
  double get monthExpense => expense(current);
  double get net => monthIncome - monthExpense;
  double walletBalance(String wallet) => entries.where((e) => e.wallet == wallet)
      .fold(0.0, (sum, e) => sum + e.amount);
  List<FinanceEntry> get sorted => [...entries]..sort((a, b) => b.date.compareTo(a.date));
  List<FinanceEntry> get expenses => current.where((e) => e.isExpense).toList();
  Map<String, double> get categories {
    final totals = <String, double>{};
    for (final e in expenses) {
      totals.update(e.category, (sum) => sum - e.amount, ifAbsent: () => -e.amount);
    }
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  // Compare elapsed calendar days, not a partial month against a full month.
  List<FinanceEntry> get previousComparable {
    final start = DateTime(now.year, now.month - 1);
    final lastDay = DateTime(now.year, now.month, 0).day;
    final elapsed = now.day.clamp(1, lastDay).toInt();
    return between(start, DateTime(start.year, start.month, elapsed + 1));
  }

  List<DateTime> get months => List.generate(6, (i) => DateTime(now.year, now.month - 5 + i));
  List<FinanceEntry> monthRows(DateTime month) =>
      between(month, DateTime(month.year, month.month + 1));
  double endBalance(DateTime month) => entries
      .where((e) => e.date.isBefore(DateTime(month.year, month.month + 1)))
      .fold(0.0, (sum, e) => sum + e.amount);
}
