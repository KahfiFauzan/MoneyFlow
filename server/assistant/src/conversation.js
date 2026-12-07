// New conversation protocol. Legacy public-topic requests remain supported.
// Defense in depth, not a complete personal-information detector.
const identifiers = /(?:[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}|(?:\d[ -]?){9,}|\b(?:otp|pin|cvv|cvc|password|kata sandi|token|api[ _-]?key|secret|nik|npwp|nomor rekening|nomor kartu|nomor telepon|no\.? hp)\s*[:=]\s*\S+|\b(?:otp|pin|cvv|cvc|nik|npwp|nomor rekening|nomor kartu|nomor telepon|no\.? hp)\s+\d|\b(?:nama lengkap|alamat rumah|tanggal lahir|email|nomor hp|nomor telepon|rekening|password|kata sandi)\s+(?:saya|aku|gue|gw|ku|my)\b|https?:\/\/\S+)/i;
const personal = /\b(?:saya|aku|gue|gw|milikku|my|mine|pribadi|saldoku|gajiku|utangku|hutangku|rekeningku|pengeluaranku|tabunganku|cicilanku|tagihanku)\b/i;
const money = /(?:\b(?:rp\.?|idr|usd)\s*\d|\$\s*\d|\b\d[\d.,]*\s*(?:ribu|juta|miliar|milyar|triliun|rb|jt|k|rupiah|dolar)\b|\b\d{4,}\b|\b\d{1,3}(?:[.,]\d{3})+\b)/i;
const hypothetical = /\b(?:misal(?:nya)?|contoh(?: fiktif)?|ilustrasi|hipotetis|anggap|asumsikan|hypothetical|for example)\b/i;
const records = /\b(?:saldo|saldoku|dompet|wallet|pemasukan|pendapatan|pengeluaran|belanja|arus kas|cashflow|cash flow|anggaran|budget|transaksi|kategori|tagihan|langganan|jatuh tempo|cicilan|angsuran|paylater|tabungan|utang|hutang|gaji|rekening|boros)\b/i;
const guidance = /^(?:bagaimana|gimana|cara|tips|strategi|saran|jelaskan|kenapa|mengapa|apa itu|apa bedanya|apa perbedaan|how|why|explain|what is|what are)\b/i;
const lookup = /^(?:cek|lihat|tampilkan|ringkasan|rekap|daftar|catatan|show|check|list)\s+(?:saldo|saldoku|dompet|pemasukan|pengeluaran|arus kas|anggaran|transaksi|kategori|tagihan|langganan|cicilan|angsuran|paylater|utang|hutang)\b|^(?:berapa|hitung|total|sisa)\s+(?:saldo|saldoku|pemasukan|pengeluaran|anggaran|tagihan|tabungan)\b/i;
const recorded = /\b(?:tercatat|catatanku|bulan ini|bulan lalu|hari ini|minggu ini|per dompet|semua dompet|terbesar|jatuh tempo|belum dibayar|sudah dibayar)\b/i;
const bare = /^(?:saldo|saldoku|saldo saya|dompet saya|semua dompet|tagihan|cicilan|angsuran|langganan|ringkasan|arus kas|pemasukan|pengeluaran|anggaran|transaksi|kategori pengeluaran)[!.?\s]*$/i;
const recordPersonal = /\b(?:arus kas|saldo|saldoku|tagihan|tagihanku|cicilan|cicilanku|pengeluaran|pengeluaranku|pemasukan|anggaran|kategori|boros)\b/i;
const advice = /\b(?:cara|tips|strategi|belajar|mulai|agar|supaya)\b/i;
const general = /\b(?:ideal(?:nya)?|sebaiknya|normal(?:nya)?|umumnya|secara umum|yang wajar|aturan|rumus|rekomendasi|perbedaan|pengertian|contoh|misal(?:nya)?|generally|typical|recommended)\b/i;
export function privateText(text) {
  return identifiers.test(text) || (money.test(text) && (personal.test(text) || !hypothetical.test(text)));
}
export function localRecord(text) {
  const q=text.trim();
  if (!records.test(q) || hypothetical.test(q)) return false;
  if (bare.test(q) || /^(?:saldo|saldoku|dompet|pengeluaran|pemasukan|anggaran|tagihan|cicilan|langganan|arus kas|transaksi|tabungan)(?:\s+(?:saya|aku|gue|gw))?\s+di moneyflow[!.?\s]*$/i.test(q)) return true;
  if (personal.test(q) && (recorded.test(q) || lookup.test(q) || recordPersonal.test(q)) && !advice.test(q)) return true;
  if (guidance.test(q) || (general.test(q) && !personal.test(q))) return false;
  return lookup.test(q) || recorded.test(q);
}
function validQuestion(text) {
  return typeof text==='string' && text.trim().length>0 && text.length<=1000;
}
export const privacyReply='Pesan ini mungkin memuat data pribadi atau meminta catatan akun. Data tersebut tidak diteruskan ke model online. Gunakan mode lokal untuk catatanmu, atau gunakan contoh fiktif tanpa identitas pribadi.';
export function conversation(body) {
  if (body.mode!=='conversation' || body.conversationVersion!==1 || !validQuestion(body.question))
    throw Error('INVALID_INPUT');
  const question=body.question.trim();
  if (privateText(question) || localRecord(question)) return null;
  if (body.history!==undefined && !Array.isArray(body.history)) throw Error('INVALID_INPUT');
  const pairs=[];
  for (const turn of (body.history ?? []).slice(-4).reverse()) {
    if (!turn || typeof turn!=='object' || Array.isArray(turn) ||
        !validQuestion(turn.question) || typeof turn.answer!=='string' ||
        !turn.answer.trim() || turn.answer.length>1200 ||
        privateText(turn.question) || localRecord(turn.question) ||
        identifiers.test(turn.answer)) break;
    pairs.push([{role:'user',content:turn.question.trim()},{role:'assistant',content:turn.answer.trim()}]);
  }
  return [...pairs.reverse().flat(),{role:'user',content:question}];
}
