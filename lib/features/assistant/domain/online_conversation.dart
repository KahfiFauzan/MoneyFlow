/// Privacy routing for online conversation; semantic scope belongs to the model.
/// This conservative check is not a guarantee of sensitive-data detection.
class OnlineConversation {
  static final _identifiers = RegExp(r'(?:[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}|(?:\d[ -]?){9,}|\b(?:otp|pin|cvv|cvc|password|kata sandi|token|api[ _-]?key|secret|nik|npwp|nomor rekening|nomor kartu|nomor telepon|no\.? hp)\s*[:=]\s*\S+|\b(?:otp|pin|cvv|cvc|nik|npwp|nomor rekening|nomor kartu|nomor telepon|no\.? hp)\s+\d|\b(?:nama lengkap|alamat rumah|tanggal lahir|email|nomor hp|nomor telepon|rekening|password|kata sandi)\s+(?:saya|aku|gue|gw|ku|my)\b|https?:\/\/\S+)', caseSensitive: false);
  static final _personal = RegExp(r'\b(?:saya|aku|gue|gw|milikku|my|mine|pribadi|saldoku|gajiku|utangku|hutangku|rekeningku|pengeluaranku|tabunganku|cicilanku|tagihanku)\b', caseSensitive: false);
  static final _money = RegExp(r'(?:\b(?:rp\.?|idr|usd)\s*\d|\$\s*\d|\b\d[\d.,]*\s*(?:ribu|juta|miliar|milyar|triliun|rb|jt|k|rupiah|dolar)\b|\b\d{4,}\b|\b\d{1,3}(?:[.,]\d{3})+\b)', caseSensitive: false);
  static final _hypothetical = RegExp(r'\b(?:misal(?:nya)?|contoh(?: fiktif)?|ilustrasi|hipotetis|anggap|asumsikan|hypothetical|for example)\b', caseSensitive: false);
  static final _records = RegExp(r'\b(?:saldo|saldoku|dompet|wallet|pemasukan|pendapatan|pengeluaran|belanja|arus kas|cashflow|cash flow|anggaran|budget|transaksi|kategori|tagihan|langganan|jatuh tempo|cicilan|angsuran|paylater|tabungan|utang|hutang|gaji|rekening|boros)\b', caseSensitive: false);
  static final _guidance = RegExp(r'^(?:bagaimana|gimana|cara|tips|strategi|saran|jelaskan|kenapa|mengapa|apa itu|apa bedanya|apa perbedaan|how|why|explain|what is|what are)\b', caseSensitive: false);
  static final _lookup = RegExp(r'^(?:cek|lihat|tampilkan|ringkasan|rekap|daftar|catatan|show|check|list)\s+(?:saldo|saldoku|dompet|pemasukan|pengeluaran|arus kas|anggaran|transaksi|kategori|tagihan|langganan|cicilan|angsuran|paylater|utang|hutang)\b|^(?:berapa|hitung|total|sisa)\s+(?:saldo|saldoku|pemasukan|pengeluaran|anggaran|tagihan|tabungan)\b', caseSensitive: false);
  static final _recorded = RegExp(r'\b(?:tercatat|catatanku|bulan ini|bulan lalu|hari ini|minggu ini|per dompet|semua dompet|terbesar|jatuh tempo|belum dibayar|sudah dibayar)\b', caseSensitive: false);
  static final _bare = RegExp(r'^(?:saldo|saldoku|saldo saya|dompet saya|semua dompet|tagihan|cicilan|angsuran|langganan|ringkasan|arus kas|pemasukan|pengeluaran|anggaran|transaksi|kategori pengeluaran)[!.?\s]*$', caseSensitive: false);
  static final _recordPersonal = RegExp(r'\b(?:arus kas|saldo|saldoku|tagihan|tagihanku|cicilan|cicilanku|pengeluaran|pengeluaranku|pemasukan|anggaran|kategori|boros)\b', caseSensitive: false);
  static final _advice = RegExp(r'\b(?:cara|tips|strategi|belajar|mulai|agar|supaya)\b', caseSensitive: false);
  static final _general = RegExp(r'\b(?:ideal(?:nya)?|sebaiknya|normal(?:nya)?|umumnya|secara umum|yang wajar|aturan|rumus|rekomendasi|perbedaan|pengertian|contoh|misal(?:nya)?|generally|typical|recommended)\b', caseSensitive: false);
  static final _repeat = RegExp(r'^(?:emang iya|memang iya|iya kah|iyakah|yakin|serius|benar|bener|cek lagi|hitung ulang|kok bisa|masa sih|are you sure|really)[!.?\s]*$', caseSensitive: false);

  static bool hasPrivateText(String text) => _identifiers.hasMatch(text) ||
      (_money.hasMatch(text) && (_personal.hasMatch(text) || !_hypothetical.hasMatch(text)));

  static bool requiresLocalRecord(String text) {
    final q = text.trim();
    if (!_records.hasMatch(q) || _hypothetical.hasMatch(q)) return false;
    if (_bare.hasMatch(q) || RegExp(r'^(?:saldo|saldoku|dompet|pengeluaran|pemasukan|anggaran|tagihan|cicilan|langganan|arus kas|transaksi|tabungan)(?:\s+(?:saya|aku|gue|gw))?\s+di moneyflow[!.?\s]*$', caseSensitive:false).hasMatch(q)) {
      return true;
    }
    if (_personal.hasMatch(q) && (_recorded.hasMatch(q) || _lookup.hasMatch(q) ||
        _recordPersonal.hasMatch(q)) && !_advice.hasMatch(q)) {
      return true;
    }
    if (_guidance.hasMatch(q) || (_general.hasMatch(q) && !_personal.hasMatch(q))) return false;
    return _lookup.hasMatch(q) || _recorded.hasMatch(q);
  }

  static bool canSend(String text) => text.trim().isNotEmpty && text.length <= 1000 &&
      !hasPrivateText(text) && !requiresLocalRecord(text);
  static bool isVerificationFollowup(String text) => _repeat.hasMatch(text.trim());

  static String? publicModelAnswer(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _identifiers.hasMatch(trimmed)) return null;
    return trimmed.length > 1200 ? trimmed.substring(0,1200) : trimmed;
  }

  // Only actual online replies are supplied by the page, never local data.
  static List<Map<String,String>> safeHistory(List<Map<String,String>> history) {
    final newest = <Map<String,String>>[];
    for (final turn in history.reversed.take(4)) {
      final question = turn['question'] ?? '';
      final answer = publicModelAnswer(turn['answer'] ?? '');
      if (!canSend(question) || answer == null) break;
      newest.add({'question':question.trim(),'answer':answer});
    }
    return newest.reversed.toList(growable:false);
  }
}
