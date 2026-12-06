import 'finance_entry.dart';

enum EntryKind { all, income, expense, transfer }
enum EntryPeriod { all, currentMonth, previousMonth, lastSevenDays }

class TransactionFilters {
  const TransactionFilters({
    this.query = '', this.kind = EntryKind.all,
    this.period = EntryPeriod.currentMonth, this.wallet,
  });
  final String query;
  final EntryKind kind;
  final EntryPeriod period;
  final String? wallet;

  List<FinanceEntry> apply(Iterable<FinanceEntry> entries, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final month = DateTime(now.year, now.month);
    final end = DateTime(now.year, now.month, now.day + 1);
    final previous = DateTime(now.year, now.month - 1);
    final week = DateTime(now.year, now.month, now.day - 6);
    final search = query.trim().toLowerCase();
    final result = entries.where((e) {
      if (wallet != null && e.wallet != wallet) return false;
      if (search.isNotEmpty && ![e.title, e.category, e.wallet].any(
        (v) => v.toLowerCase().contains(search))) return false;
      final matchesKind = switch (kind) {
        EntryKind.all => true,
        EntryKind.income => e.isIncome,
        EntryKind.expense => e.isExpense,
        EntryKind.transfer => e.isTransfer,
      };
      final matchesPeriod = switch (period) {
        EntryPeriod.all => true,
        EntryPeriod.currentMonth => !e.date.isBefore(month) && e.date.isBefore(end),
        EntryPeriod.previousMonth => !e.date.isBefore(previous) && e.date.isBefore(month),
        EntryPeriod.lastSevenDays => !e.date.isBefore(week) && e.date.isBefore(end),
      };
      return matchesKind && matchesPeriod;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
    return result;
  }
}

Map<DateTime, List<FinanceEntry>> groupEntriesByDay(Iterable<FinanceEntry> entries) {
  final sorted = entries.toList()..sort((a,b) => b.date.compareTo(a.date));
  final groups = <DateTime, List<FinanceEntry>>{};
  for (final entry in sorted) {
    final d = entry.date;
    final day = DateTime(d.year,d.month,d.day);
    groups.putIfAbsent(day, () => []).add(entry);
  }
  return groups;
}
