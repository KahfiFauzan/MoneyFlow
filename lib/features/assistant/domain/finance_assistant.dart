import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';
import 'assistant_context.dart';

class FinanceAssistant {
  const FinanceAssistant();
  Map<String, Object?> contextFor(FinanceSummary s, {int? budget}) => {
    'periodStart': dateLabel(s.monthStart), 'periodEnd': dateLabel(s.now),
    'recordedBalance': s.balance, 'income': s.monthIncome, 'expense': s.monthExpense,
    'net': s.net, 'budget': budget, 'expenseCount': s.expenses.length,
    'previousComparableExpense': s.expense(s.previousComparable),
    'previousComparableCount': s.previousComparable.where((e) => e.isExpense).length,
    'categories': s.categories,
  };

  String answer(String question, FinanceSummary s, {int? budget}) {
    final q = question.toLowerCase();
    final spending = s.monthExpense, income = s.monthIncome;
    final top = s.categories.entries.firstOrNull;
    final period = 'Periode 1–${s.now.day} ${monthLabel(s.now)}.';
    if (q.contains('anggaran') || q.contains('budget')) {
      if (budget == null) return 'Belum ada anggaran untuk bulan ini. Atur anggaran di Ringkasan.';
      final remaining = budget - spending;
      final status = remaining >= 0 ? 'Sisa ${idr(remaining)}' : 'Melebihi batas ${idr(-remaining)}';
      return '$period Pengeluaran ${idr(spending)} dari anggaran ${idr(budget)}. $status.';
    }
    if (q.contains('saldo')) {
      return 'Saldo tercatat seluruh dompet: ${idr(s.balance)}. '
        'Arus kas bersih bulan ini: ${idr(s.net)}. Saldo kartu e-money terpisah.';
    }
    if (q.contains('bulan lalu') || q.contains('tren') || q.contains('banding')) {
      final previous = s.expense(s.previousComparable);
      if (previous <= 0) return 'Tidak ada pengeluaran pada periode pembanding bulan lalu. Persentase perubahan tidak dapat dihitung.';
      final delta = (spending - previous) / previous * 100;
      return '$period Pengeluaran ${idr(spending)}, dibanding ${idr(previous)} '
        'pada rentang tanggal sebanding bulan lalu. Perubahan ${delta.toStringAsFixed(1)}%.';
    }
    if (q.contains('pemasukan') || q.contains('arus kas')) {
      return '$period Pemasukan ${idr(income)}, pengeluaran ${idr(spending)}, '
        'arus kas bersih ${idr(s.net)}. Transfer antar dompet tidak dihitung sebagai pemasukan atau pengeluaran.';
    }
    const noExpenses = 'Belum ada pengeluaran tercatat dalam periode ini. Saya tidak dapat menilai pola belanja tanpa data.';
    if (q.contains('transaksi') || q.contains('terbesar')) {
      if (top == null) return noExpenses;
      final sorted = [...s.expenses]..sort((a, b) => a.amount.compareTo(b.amount));
      final details = sorted.take(3).map((e) =>
        '${e.title} — ${idr(-e.amount)} (${dateLabel(e.date)})').join('\n');
      return '$period Tiga pengeluaran terbesar:\n$details';
    }
    if (q.contains('hemat') || q.contains('tabung') || q.contains('boros')) {
      if (top == null) return noExpenses;
      final share = (100 * top.value / spending).toStringAsFixed(1);
      final incomeNote = income > 0
          ? 'Pengeluaran setara ${(100 * spending / income).toStringAsFixed(1)}% dari pemasukan tercatat.'
          : 'Pemasukan belum tercatat.';
      return '$period Pengeluaran ${idr(spending)}. Kategori terbesar: ${top.key} '
        '(${idr(top.value)}, $share%). Simulasi pengurangan 10% pada kategori ini: ${idr(top.value * .10)}. '
        'Periksa kebutuhan pokok sebelum memotong pengeluaran. $incomeNote';
    }
    if (q.contains('kategori') || q.contains('pengeluaran') || q.contains('belanja')) {
      if (top == null) return noExpenses;
      final details = s.categories.entries.map((e) => '${e.key} — ${idr(e.value)}').join('\n');
      return '$period Total pengeluaran ${idr(spending)}.\n$details';
    }
    final publicTopic = AssistantContext.publicTopic(question);
    if (publicTopic == 'greeting' || publicTopic == 'connection_test') {
      return 'Halo! Asisten lokal MoneyFlow siap. Untuk menguji model Gemini atau OpenRouter, pilih AI Online dan ketik tes.';
    }
    if (publicTopic != null) {
      return 'Topik ini memerlukan penjelasan umum dari AI Online. Pilih AI Online jika ingin menggunakan Gemini atau OpenRouter.';
    }
    return 'Mode lokal memahami pertanyaan tentang saldo, pemasukan, pengeluaran, kategori, anggaran, tren, transaksi terbesar, dan simulasi hemat. Pertanyaan lain memerlukan layanan AI yang dikonfigurasi.';
  }
}
