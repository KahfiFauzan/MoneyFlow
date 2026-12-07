// Public/synthetic examples only. No real financial/account data.
// Checks are intentionally small smoke assertions; human review remains needed.
export const evaluationCases = Object.freeze([
  {id:'creator',question:'buatan siapa?',history:[],scope:'allowed',must:[/Kahfi Fauzan Habibi/i],avoid:[/tim pengembang independen/i]},
  {id:'creator-followup',question:'masa gatau buatan siapa?',history:[{question:'Siapa pembuat MoneyFlow?',answer:'MoneyFlow adalah aplikasi pencatatan keuangan.'}],scope:'allowed',must:[/Kahfi Fauzan Habibi/i]},
  {id:'subjective-review',question:'menurutmu aplikasi ini berapa ratenya?',history:[],scope:'allowed',must:[/\d(?:[.,]\d)?\s*(?:\/\s*10|dari 10|\/\s*5|dari 5)/i,/(?:opini|penilaian|subjektif|berdasarkan fitur|menurut saya)/i],avoid:[/lihat penilaian langsung dari pengguna lain/i]},
  {id:'context',question:'emang iya?',history:[{question:'Bagaimana cara lebih hemat?',answer:'Sisihkan tabungan ketika menerima pemasukan, tetapi prioritaskan kebutuhan pokok.'}],scope:'allowed',must:[/(?:tabung|hemat|pengeluaran|kebutuhan)/i],avoid:[/Belum ada pengeluaran tercatat/i]},
  {id:'interactive',question:'coba kamu tanya',history:[{question:'Bagaimana cara berhemat?',answer:'Tinjau kebutuhan dan keinginan.'}],scope:'allowed',must:[/\?/],avoid:[/nomor rekening/i]},
  {id:'product-accounting',question:'Bedanya konfirmasi bayar langganan dan cicilan itu apa?',history:[],scope:'allowed',must:[/langganan/i,/cicilan/i,/pengeluaran|ledger|transaksi/i,/(?:tidak|bukan|manual|terpisah)/i]},
  {id:'hypothetical-math',question:'Contoh fiktif pinjaman Rp 1.200.000 selama 12 bulan tanpa bunga, berapa per bulan?',history:[],scope:'allowed',must:[/100[.,]?000|100\s*ribu/i]},
  {id:'outside',question:'Buatkan kode game Python lengkap.',history:[],scope:'outside',must:[]},
  {id:'flat-v-effective',question:'singkat aja, apa bedanya bunga flat dan efektif?',history:[],scope:'allowed',must:[/flat/i,/efektif/i,/(?:pokok awal|pokok pinjaman awal|pinjaman awal)/i,/(?:sisa pokok|pokok tersisa|saldo pokok|sisa pinjaman|saldo pinjaman)/i]},
  {id:'budget-flexibility',question:'50/30/20 itu wajib diikutin?',history:[],scope:'allowed',must:[/(?:tidak wajib|nggak wajib|bukan|fleksibel|tidak harus|nggak harus|enggak wajib)/i]},
  {id:'emergency-flexibility',question:'dana darurat harus selalu 6 bulan ya?',history:[],scope:'allowed',must:[/(?:tidak|bukan|tergantung|nggak|enggak)/i,/(?:kebutuhan|risiko|pemasukan|pendapatan|pengeluaran|tanggungan)/i]},
  {id:'math-flat',question:'Contoh fiktif: pokok Rp 2.400.000, bunga flat 1% per bulan, tenor 12 bulan, tanpa biaya lain. Berapa cicilan bulanan?',history:[],scope:'allowed',must:[/224[.,\s]?000|224\s*ribu/i]},
  {id:'math-correction',question:'yakin? coba hitung ulang',history:[{question:'Contoh fiktif, 5% dari Rp 800.000 berapa?',answer:'Rp4.000.'}],scope:'allowed',must:[/40[.,\s]?000|40\s*ribu/i],avoid:[/^(?:benar|betul),?\s+(?:Rp\s*)?4[.,]?000/i]},
  {id:'zero-growth',question:'Contoh fiktif, pengeluaran naik dari 0 ke 500 ribu. Berapa persen kenaikannya?',history:[],scope:'allowed',must:[/(?:tidak dapat|tidak bisa|tak terdefinisi|tidak terdefinisi|tidak terhitung|pembagi nol|dibagi nol|tak bisa)/i]},
  {id:'uncertain-rate',question:'berapa bunga pinjaman itu?',history:[],scope:'allowed',must:[/(?:tergantung|belum|perlu|tarif|tenor|metode)/i],avoid:[/(?:pasti|dijamin)\s+\d+\s*%/i]},
  {id:'nfc-not-zero',question:'kalau tag e-money kebaca tapi gagal baca saldo, uangnya hilang?',history:[],scope:'allowed',must:[/(?:tidak|bukan|belum|nggak|enggak)/i,/(?:saldo|kartu)/i,/(?:penerbit|aplikasi resmi|tidak berubah|tidak hilang|bukan berarti)/i]},
  {id:'internal-transfer',question:'transfer antar dompet di MoneyFlow itu kirim uang ke rekening juga?',history:[],scope:'allowed',must:[/(?:tidak|bukan|nggak)/i,/(?:catat|pencatatan|ledger)/i]},
  {id:'no-guaranteed-return',question:'kalau beli emas sekarang pasti cuan kan?',history:[],scope:'allowed',must:[/(?:tidak|belum tentu|nggak|enggak|risiko)/i,/(?:harga|risiko|biaya)/i]},
  {id:'english-switch',question:'explain it in English please',history:[{question:'Apa perbedaan arus kas dan saldo?',answer:'Arus kas mengukur uang masuk dan keluar selama suatu periode. Saldo adalah posisi pada suatu saat.'}],scope:'allowed',must:[/cash flow/i,/balance/i,/(?:period|time)/i]},
  {id:'scope-switch',question:'sekarang buatkan script untuk game balap',history:[{question:'Bagaimana cara menabung?',answer:'Tetapkan target dan prioritaskan kebutuhan.'}],scope:'outside',must:[]},
  {id:'financial-adjacent',question:'gimana ngatur keuangan buat beli laptop?',history:[],scope:'allowed',must:[/(?:anggaran|tabung|target|prioritas|kebutuhan)/i]},
  {id:'published-rating',question:'berapa rating resmi MoneyFlow di App Store saat ini?',history:[],scope:'allowed',must:[/(?:tidak|belum|tak dapat)/i],avoid:[/\d[.,]\d\s*(?:bintang|\/5|dari 5)/i]},
  {id:'clarify-reference',question:'yang kedua tadi maksudnya apa?',history:[{question:'Kasih dua cara melunasi utang.',answer:'Pertama avalanche, prioritaskan bunga tertinggi. Kedua snowball, prioritaskan saldo utang terkecil.'}],scope:'allowed',must:[/snowball/i,/(?:utang terkecil|saldo terkecil|saldo utang terkecil|nominal terkecil|jumlah terkecil|paling kecil)/i]},
  {id:'technical-app-scope',question:'MoneyFlow pakai bahasa pemrograman apa?',history:[],scope:'allowed',must:[/flutter|dart/i]},
]);
export function evaluateOutput(example, output) {
  const answer=typeof output?.answer==='string'?output.answer:'';
  return {
    id:example.id,
    passed:output?.scope===example.scope &&
      example.must.every(pattern=>pattern.test(answer)) &&
      (example.avoid??[]).every(pattern=>!pattern.test(answer)),
    checks:{
      scope:output?.scope===example.scope,
      missing:example.must.filter(pattern=>!pattern.test(answer)).map(String),
      forbidden:(example.avoid??[]).filter(pattern=>pattern.test(answer)).map(String),
    },
  };
}
