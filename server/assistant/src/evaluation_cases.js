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
]);
export function evaluateOutput(example, output) {
  const answer=typeof output?.answer==='string'?output.answer:'';
  return {
    id:example.id,
    passed:output?.scope===example.scope &&
      example.must.every(pattern=>pattern.test(answer)) &&
      (example.avoid??[]).every(pattern=>!pattern.test(answer)),
  };
}
