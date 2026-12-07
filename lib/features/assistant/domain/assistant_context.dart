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
    return RegExp(r'\b(bagaimana|gimana|cara|tips|strategi|saran|jelaskan|mengapa|kenapa|apakah|rekomendasi|how|why|explain|advice|suggest|should|compare)\b|\bapa (itu|bedanya|perbedaan|manfaat|risiko)\b|\bwhat (is|are|does)\b|\bhow to\b').hasMatch(q);
  }

  /// A public topic identifier, never raw account information or chat history.
  /// Restrict the free external AI to generic educational questions.
  static String? publicTopic(String question) {
    final q = question.trim().toLowerCase();
    // Exact harmless short messages map to fixed public prompts, never raw text.
    if (RegExp(r'^(?:halo|hai|hi|hello|hey|hei|selamat (?:pagi|siang|sore|malam)|assalamualaikum)[!.?\s]*$').hasMatch(q)) return 'greeting';
    if (RegExp(r'^(?:tes|test|testing|coba|uji|ping|tes ai|test ai|coba ai|tes koneksi|cek koneksi ai|ai online|apa ai aktif|apakah ai aktif|apakah ai online|are you online|are you working)[!.?\s]*$').hasMatch(q)) return 'connection_test';
    if (RegExp(r'^(?:bantuan|help|bisa bantu apa|kamu bisa apa|apa yang bisa kamu lakukan|apa saja yang bisa dibantu|what can you do|fitur moneyflow|fitur aplikasi)[!.?\s]*$').hasMatch(q)) return 'app';
    final shortTopic = RegExp(r'^(?:dana darurat|emergency fund|pay ?later|spaylater|gopaylater|bunga|interest|nfc|e-money|emoney|flazz|brizzi|tapcash|kartu kredit|kartu debit|credit card|debit card|investasi|investment|saham|stock|reksa dana|inflasi|inflation|keamanan|security|penipuan|fraud|phishing|scam|moneyflow)[!.?\s]*$').hasMatch(q);
    if ((!isGuidanceQuestion(q) && !shortTopic) || RegExp(r'\d|@|\b(saya|aku|gue|gw|pribadi|rekeningku|saldoku|my|mine|password|otp|cvv|cvc|pin)\b',caseSensitive:false).hasMatch(q)) {
      return null;
    }
    const topics = <String,String>{
      'emergency': r'dana darurat|emergency fund',
      'paylater': r'paylater|pay later|spaylater|gopaylater|buy now pay later',
      'interest': r'bunga|interest|persentase|percentage',
      'installments': r'cicilan|angsuran|installment',
      'debt': r'utang|hutang|pinjaman|debt|loan|borrowing',
      'subscriptions': r'langganan|subscription|recurring payment',
      'nfc': r'nfc|e-money|emoney|flazz|brizzi|tapcash',
      'cards': r'kartu kredit|kartu debit|credit card|debit card|prepaid card|kartu bank',
      'transfer': r'transfer',
      'wallet': r'dompet|wallet',
      'transactions': r'transaksi|transaction|pencatatan|record keeping',
      'cashflow': r'arus kas|cash flow|cashflow|pemasukan|income|pengeluaran|expense',
      'budget': r'anggaran|budget|budgeting|alokasi',
      'saving': r'hemat|menabung|tabungan|saving|savings|nabung',
      'investment': r'investasi|investment|saham|stock|reksa dana|emas|gold',
      'inflation': r'inflasi|inflation',
      'security': r'keamanan|security|penipuan|fraud|phishing|scam',
      'app': r'moneyflow|fitur aplikasi|app features',
    };
    for (final entry in topics.entries) {
      if (RegExp(entry.value,caseSensitive:false).hasMatch(q)) {
        return entry.key;
      }
    }
    return null;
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
      return 'Buka menu NFC & kartu e-money. Android dan iPhone yang memiliki izin NFC dapat mengenali tag yang kompatibel. Android memiliki pembaca saldo eksperimental untuk Mandiri e-money, Flazz, BRIZZI dan TapCash yang kompatibel. iOS masih Mandiri dengan izin NFC; kartu yang tidak terbaca dapat dicatat manual. Periksa saldo dengan aplikasi penerbit. MoneyFlow tidak membaca saldo bank atau melakukan top-up.';
    }
    return null;
  }
}
