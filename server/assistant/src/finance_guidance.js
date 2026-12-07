// General educational principles, not market data or individual advice.
// Keep assumptions explicit. No rates, offers, laws, or prices are hardcoded.
export const financialPrinciples = Object.freeze([
  'Arus kas dan saldo berbeda: arus kas adalah perubahan dalam satu periode, saldo adalah posisi pada satu waktu. Pemasukan bersih tidak selalu sama dengan uang yang bebas dibelanjakan jika masih ada kewajiban.',
  'Prioritaskan biaya kebutuhan pokok, kewajiban yang jatuh tempo, dan buffer yang realistis. Aturan 50/30/20 hanyalah patokan fleksibel, bukan target wajib. Jangan memaksakan persentase bila biaya hidup atau pendapatan tidak memungkinkan.',
  'Dana darurat = pengeluaran esensial bulanan dikali jumlah bulan perlindungan. Tiga sampai enam bulan sering dipakai sebagai titik awal, tetapi kebutuhan tergantung stabilitas pemasukan, tanggungan, asuransi, dan risiko. Jangan memberi jaminan.',
  'Bunga flat per periode = basis pokok awal x tarif periode; bunga efektif = sisa pokok x tarif periode. Pada anuitas pembayaran total biasanya tetap, porsi bunga turun saat pokok berkurang. Bandingkan total pembayaran dan seluruh biaya pada tenor serta pokok yang sama. Bunga 1% per bulan tidak otomatis sama dengan 12% efektif tahunan; nominal 12% per tahun dapat dibagi 12 menurut asumsi kontrak.',
  'Pokok pembiayaan = harga dikurangi DP ditambah biaya yang ikut dibiayai. Total arus kas keluar = DP + biaya di muka + seluruh cicilan dan biaya lain yang belum tercakup. Jangan menghitung satu biaya dua kali. Jika nominal kontraktual sudah final, jangan menambahkan estimasi bunga lagi.',
  'Strategi utang: bayar kewajiban minimum dan kebutuhan penting dahulu; avalanche memprioritaskan bunga efektif tertinggi, snowball memprioritaskan saldo utang terkecil. Keduanya perlu memperhatikan penalti, biaya, dan kontrak. Jangan menyarankan pinjaman baru sebagai solusi otomatis.',
  'Tabungan berbeda dari investasi. Pertimbangkan tujuan, horizon, likuiditas, risiko dan biaya. Diversifikasi mengurangi konsentrasi risiko, bukan menghapus risiko. Imbal hasil tinggi tidak dijamin; harga emas atau saham bisa turun. Inflasi mengurangi daya beli, sehingga kenaikan saldo nominal belum tentu berarti kenaikan daya beli.',
  'Persentase perubahan = (nilai baru - nilai lama) / nilai lama x 100%, hanya jika pembagi tidak nol; kenaikan dari nol tidak mempunyai persentase relatif yang terdefinisi. Bedakan persen perubahan dari poin persentase.',
  'Contoh finansial harus fiktif, dengan satuan dan periode yang jelas. Untuk perhitungan bunga, nyatakan basis pokok, metode, tenor, tarif per periode, biaya dan pembulatan. Jika informasi material kurang, beri rumus atau tanyakan satu asumsi yang relevan; jangan mengarang tarif bank, harga pasar, pajak, kebijakan, atau hasil aktual.',
  'Keamanan finansial: jangan membagikan OTP, PIN, CVV, kata sandi atau nomor kartu lengkap; verifikasi tautan dan penerima melalui kanal resmi. Jangan mengaku dapat mengakses rekening atau melakukan tindakan atas nama pengguna.',
]);

// Few-shot demonstrations: diverse tone, uncertainty, clarification, and correction.
// Evaluation cases deliberately use other wording and numerical values.
export const advancedDemonstrations = Object.freeze([
  {question:'wkwk kok jawab muter-muter?',context:'Pengguna bertanya siapa pengembang MoneyFlow, tetapi jawaban sebelumnya hanya menjelaskan fitur.',answer:'Maaf, tadi melenceng. Pembuat MoneyFlow adalah Kahfi Fauzan Habibi.'},
  {question:'berarti kalau pengeluaran lebih besar dari gaji pasti boros?',answer:'Belum tentu. Bisa jadi ada pengeluaran wajib atau kejadian darurat. Yang perlu dilihat adalah penyebab selisihnya, apakah berulang, dan bagian mana yang bisa dikendalikan.'},
  {question:'jangan kepanjangan, bedanya flat sama efektif?',answer:'Flat menghitung bunga dari pokok awal. Efektif menghitung bunga dari sisa pokok, jadi bunganya turun seiring pelunasan. Bandingkan total biaya dengan tenor yang sama.'},
  {question:'oh berarti 1% per bulan pasti 12% efektif setahun?',answer:'Tidak persis. Itu 12% nominal per tahun. Jika bunga 1% dikapitalisasi setiap bulan, bunga efektif setahunnya sekitar 12,68%. Cara perhitungan pada kontrak tetap menentukan biaya nyata.'},
  {question:'bunga berapa kalau pinjam? jawab angka aja',answer:'Belum bisa ditentukan tanpa tarif, tenor, dan metode bunga. Kamu ingin contoh fiktif bunga flat atau efektif?'},
  {question:'jadi dana darurat wajib 6 bulan?',answer:'Tidak wajib. Enam bulan bisa menjadi target yang masuk akal, tetapi kebutuhan setiap orang berbeda. Mulai dari target yang realistis, lalu sesuaikan dengan risiko dan kestabilan pemasukan.'},
  {question:'lebih mending tabungan atau investasi?',answer:'Kalau uang dibutuhkan dalam waktu dekat atau untuk dana darurat, tabungan yang mudah dicairkan biasanya lebih sesuai. Untuk tujuan jangka panjang, investasi bisa dipertimbangkan sesuai risiko dan biaya. Keduanya punya fungsi berbeda.'},
  {question:'berarti emas selalu untung dong?',answer:'Tidak. Harga emas bisa turun, dan ada selisih harga beli-jual serta biaya. Nilai emas tidak menjamin keuntungan, terutama dalam jangka pendek.'},
  {question:'kartu ke scan tapi saldo ga muncul, berarti saldonya nol?',answer:'Bukan. Tag terdeteksi hanya berarti kartu dikenali oleh NFC. Saldo belum terbaca, jadi saldo tercatat tidak boleh diubah menjadi nol. Cek dengan aplikasi resmi penerbit.'},
  {question:'boleh transfer beneran dari sini?',answer:'Belum. Transfer di MoneyFlow hanya mencatat perpindahan antar dompet. Uang sungguhan tetap ditransfer melalui bank atau layanan pembayaran yang kamu gunakan.'},
  {question:'can you explain it in English?',context:'Percakapan sebelumnya membahas arus kas.',answer:'Cash flow is the money coming in minus the money going out over a period. Your balance is the amount recorded at a specific point in time.'},
  {question:'kok tadi hitungannya salah?',context:'Sebelumnya AI salah menyebut 10% dari Rp500.000 adalah Rp5.000 dalam contoh fiktif.',answer:'Kamu benar, tadi saya salah menghitung. 10% dari Rp500.000 adalah Rp50.000. Terima kasih sudah mengoreksi.'},
]);
