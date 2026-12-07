import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/core/formatters.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/assistant/domain/finance_assistant.dart';

FinanceEntry row(String id, double amount, DateTime date, {String wallet = 'Bank', String? transferId}) =>
    FinanceEntry(id: id, title: id, amount: amount, category: 'Makanan', wallet: wallet,
        date: date, transferId: transferId);

void main() {
  final now = DateTime(2026, 12, 6);
  test('internal transfer changes wallet balances but not cash flow', () {
    final s = FinanceSummary([
      row('salary', 100000, now),
      row('out', -25000, now, transferId: 'x'),
      row('in', 25000, now, wallet: 'Tunai', transferId: 'x'),
      row('food', -10000, now, wallet: 'Tunai'),
    ], now: now);
    expect(s.balance, 90000);
    expect(s.monthIncome, 100000);
    expect(s.monthExpense, 10000);
    expect(s.walletBalance('Bank'), 75000);
    expect(s.walletBalance('Tunai'), 15000);
    expect(s.categories, {'Makanan': 10000.0});
  });
  test('compares same elapsed days and excludes future records from current period', () {
    final s = FinanceSummary([
      row('old', -3000, DateTime(2026, 11, 6, 23)),
      row('later', -9000, DateTime(2026, 11, 7)),
      row('current', -6000, now),
      row('future', -5000, DateTime(2026, 12, 7)),
    ], now: now);
    expect(s.monthExpense, 6000);
    expect(s.expense(s.previousComparable), 3000);
    expect(const FinanceAssistant().answer('bandingkan bulan lalu', s), contains('100.0%'));
  });
  test('empty and unknown questions do not invent amounts', () {
    final s = FinanceSummary([], now: now);
    expect(const FinanceAssistant().answer('anggaran', s), contains('Belum ada anggaran'));
    expect(const FinanceAssistant().answer('pengeluaran', s), contains('Belum ada pengeluaran'));
    expect(const FinanceAssistant().answer('saldo', s), contains('Rp 0'));
  });
  test('validates integer rupiah inputs', () {
    expect(parseRupiah('1.250.000'), 1250000);
    expect(parseRupiah('1000'), 1000);
    expect(parseRupiah('1,5'), isNull);
    expect(parseRupiah('1.2'), isNull);
    expect(parseRupiah('-1'), isNull);
    expect(parseRupiah('1000000000000'), isNull);
  });
  test('budget and category insights use recorded data only', () {
    final s = FinanceSummary([row('food', -10000, now)], now: now);
    final assistant = const FinanceAssistant();
    expect(assistant.answer('anggaran', s, budget: 5000), contains('Rp 5.000'));
    final data = assistant.contextFor(s, budget: 5000);
    expect(data['expense'], 10000);
    expect(data.containsKey('transactions'), isFalse);
  });
}
