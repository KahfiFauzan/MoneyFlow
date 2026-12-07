import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../wallets/domain/wallet.dart';

/// Local-only facts that are not part of the existing cloud API schema.
class AssistantContext {
  const AssistantContext({required this.summary, required this.wallets, this.subscriptions});
  final FinanceSummary summary;
  final List<Wallet> wallets;
  // Null means the data is not available, not that there are no subscriptions.
  final List<Subscription>? subscriptions;

  /// Advice/explanation requests are not the same as exact personal-record lookups.
  /// Cloud mode routes these to the model without sending raw wallet/card records.
  static bool isGuidanceQuestion(String question) {
    final q = question.trim().toLowerCase();
    return RegExp(r'\b(bagaimana|gimana|cara|tips|strategi|saran|jelaskan|mengapa|kenapa|apakah|rekomendasi|how|why|explain|advice|suggest|should)\b|\bapa (itu|bedanya|manfaat|risiko)\b|\bwhat (is|are|does)\b|\bhow to\b').hasMatch(q);
  }

  String? answer(String question) {
    final q = question.toLowerCase();
    if (q.contains('langganan') || q.contains('tagihan') || q.contains('jatuh tempo') ||
        q.contains('youtube') || q.contains('spotify') || q.contains('netflix')) {
      final source = subscriptions;
      if (source == null) {
        return 'Jadwal langganan belum dapat dimuat. Buka menu Langganan untuk memeriksa koneksi dan catatan.';
      }
      final active = orderedSubscriptions(source).where((row) => row.active).toList();
      if (active.isEmpty) return 'Belum ada langganan aktif yang tercatat.';
      final today = calendarDay(summary.now);
      final until = DateTime(today.year, today.month, today.day + 7);
      final due = active.where((row) => !row.due.isAfter(until)).toList();
      final total = monthlySubscriptionTotal(active);
      final upcoming = due.fold<int>(0, (sum, row) => sum + row.amount);
      final listing = active.take(8).map((row) =>
        '• ${row.name}: ${idr(row.amount)} / ${row.cycle.label.toLowerCase()} — ${dateLabel(row.due)}').join('\n');
      final more = active.length > 8 ? '\n… dan ${active.length - 8} langganan lainnya.' : '';
      return '${active.length} langganan aktif, dengan estimasi biaya ${idr(total)} per bulan.\n\n'
        'Jatuh tempo hingga 7 hari ke depan (termasuk terlambat): ${due.length} tagihan, total ${idr(upcoming)}.\n\n'
        '$listing$more\n\nNominal ini berasal dari catatanmu, bukan tagihan langsung penyedia.';
    }
    if (q.contains('saldo') || q.contains('dompet')) {
      final matches = wallets.where((wallet) {
        final name = wallet.name.trim().toLowerCase();
        return name.isNotEmpty && q.contains(name);
      }).toList();
      if (matches.isNotEmpty || q.contains('per dompet') || q.contains('semua dompet')) {
        final rows = matches.isEmpty ? wallets : matches;
        if (rows.isEmpty) return 'Belum ada dompet tercatat.';
        final listing = rows.take(12).map((wallet) =>
          '• ${wallet.name}: ${idr(summary.walletBalance(wallet.name))}').join('\n');
        return 'Saldo berdasarkan transaksi yang kamu catat:\n\n$listing'
          '${rows.length > 12 ? '\n… dan ${rows.length - 12} dompet lainnya.' : ''}'
          '\n\nIni bukan saldo rekening bank secara langsung.';
      }
    }
    if (q.contains('nfc') || q.contains('e-money') || q.contains('emoney')) {
      return 'Buka menu NFC & kartu e-money. Android dan iPhone yang memiliki izin NFC dapat mengenali tag yang kompatibel. Cek saldo eksperimental tersedia untuk Mandiri e-money tertentu; Flazz, BRIZZI dan TapCash masih dicatat manual. Periksa saldo dengan aplikasi penerbit. MoneyFlow tidak membaca saldo bank atau melakukan top-up.';
    }
    return null;
  }
}
