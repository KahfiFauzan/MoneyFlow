# MoneyFlow — CARD_SYSTEM.md

Status: **Spesifikasi desain target, bukan status implementasi.**
Baca [DESIGN.md](DESIGN.md) terlebih dahulu. Dokumen ini memperinci sistem kartu Dompet dan galeri pemilihan kartu untuk Flutter (Android, iOS, dan preview Chrome). Acuan interaksi: screenshot yang diberikan pemilik proyek dan prinsip fast-action SAVVR. Jangan menyalin artwork, komposisi, merek MoneyFlow, atau aset aplikasi referensi.

## 1. Tujuan

MoneyFlow adalah pencatat keuangan, bukan penerbit kartu atau aplikasi pembayaran. Kartu harus terasa seperti benda fisik atau representasi dompet digital yang dirancang dengan sengaja, bukan kotak berwarna dengan nama bank.

- Identitas provider mudah dikenali melalui nama produk, tipografi, warna, material, dan motif original.
- Tampilan saldo, aktivitas, dan aksi mengikuti dompet yang dipilih.
- Satu komponen kartu digunakan di carousel, galeri, editor, detail, dan preview.
- Semua elemen interaktif memiliki fungsi nyata. Tidak ada tombol palsu, angka finansial dummy di produksi, atau klaim sinkronisasi bank.
- Jangan menulis ulang aplikasi hanya untuk mengubah artwork kartu.

## 2. Anatomi kartu

Gunakan artboard **320 × 202** dengan rasio 1.584:1 (mendekati kartu fisik). Koordinat desain di bawah merupakan acuan untuk digambar secara responsif, bukan ukuran layar tetap.

| Bagian | Posisi pada artboard | Aturan |
| --- | --- | --- |
| Permukaan | x0, y0, w320, h202 | Corner radius 15–17; clip artwork mengikuti bentuk kartu |
| Provider | x18, y18 | 21–25 px, weight 600–700, maksimal satu baris |
| Jenis | kanan atas, inset 18 | Label singkat BANK, DEBIT, KREDIT, DIGITAL, E-MONEY, TUNAI atau MANUAL sesuai metadata |
| Nama produk | x18, y48 | 12–15 px, kontras jelas, satu baris |
| Motif utama | area kanan sekitar 40% | Satu bentuk khas dan maksimal satu motif sekunder; hindari area teks |
| Detail material | area tengah atau pinggir | Simbol chip abstrak untuk ilustrasi kartu fisik jika relevan; tidak menyerupai pola chip autentik |
| Identitas dompet | kiri bawah, inset 18 | Nama dompet yang benar-benar dimiliki pengguna, ellipsis jika panjang |
| Wordmark | kanan bawah, inset 18 | moneyflow. kecil, tidak menyerupai endorsement provider |

### 2.1 Realisme material

- Matte: permukaan solid, tekstur mikro tipis, edge highlight 1 px.
- Metal Gold/Silver/Platinum: brushed grain original yang sangat halus dan pantulan sempit; bukan gradient pelangi atau efek krom berlebihan.
- Black/Titanium: kontras tonal yang terukur, motif geometris dan tipografi jelas.
- Digital: desain lebih bersih, tanpa chip atau detail fisik yang tidak relevan.
- Tunai: ilustrasi abstrak lembar uang/lipatan dompet; tidak meniru desain rupiah resmi dan tidak menggunakan bingkai kartu debit.
- Gunakan tekstur procedurally generated yang deterministik atau aset original lokal. Opacity tekstur target 0.02–0.06. Bayangan kartu ringan untuk membedakan lapisan fisik saja, tidak dipakai di seluruh UI.
- Pengecualian terbatas terhadap larangan gradient pada DESIGN.md: highlight material kartu yang halus diperbolehkan di dalam artwork kartu; latar halaman, panel, dan tombol tetap flat. Jangan menambahkan glitter, glow, shimmer looping, atau bayangan berlapis.
- Tidak perlu menampilkan nomor kartu, tanggal berlaku, nama pemegang rekaan, CVV, magnetic stripe, hologram, logo jaringan pembayaran, atau simbol NFC yang memberi kesan dukungan pembayaran. Identitas dompet adalah nama yang dimasukkan pengguna, bukan data kredensial.
- Saldo utama berada **di luar muka kartu** pada carousel; galeri tidak menampilkan saldo. Detail hanya menampilkan saldo yang benar-benar tercatat, dengan kontrol privasi konsisten.

## 3. Visual per provider

Palet di bawah merupakan **arah desain original MoneyFlow**, bukan spesifikasi warna resmi atau klaim produk bank. Nama dan ID mengacu pada katalog development yang sudah ada. Jika nama produk berubah atau aset resmi akan digunakan, verifikasi sumber dan hak pakai terlebih dahulu. Aset resmi bukan prasyarat untuk membuat desain berkualitas.

| Preset / provider | Base | Accent | Motif/material yang harus berbeda |
| --- | --- | --- | --- |
| bca-xpresi | #293D91 | #86B7EF / #E9BE71 | Dua bidang diagonal berpotongan dengan ruang teks bersih, satin muda |
| bca-blue | #1858A0 | #8BBDEB | Garis lengkung berlapis yang keluar dari tepi kanan, matte |
| bca-gold / bca-platinum / bca-prioritas | #DFC58C / #BBC6D1 / #202633 | #8C672E / #65758A / #B6C3D2 | Motif BCA konsisten; finish material berbeda, bukan sekadar warna |
| mandiri-livin | #174B8A | #F0C75E | Pita kurva tunggal dengan aksen kuning, gaya virtual |
| mandiri-gold / silver / platinum / titanium / prioritas | #DFC58C / #D4DCE5 / #BBC6D1 / #505C6B / #202633 | #987139 / #718397 / #63778B / #B7C3D3 / #D1AD65 | Ribbon lipat khas Mandiri, brushed metal sesuai finish |
| bni | #F1EDE4 | #C74918 / #08776D | Bidang off-white, potongan oranye dan garis hijau kebiruan |
| bni-gold / bni-platinum | #DFC58C / #BBC6D1 | #C74918 | Geometri diagonal BNI dengan finish yang berbeda |
| bri / bri-britama | #1858A0 / #182D50 | #79B8F2 | Jalur garis biru tegas dengan bidang gelap di tepi |
| bri-britama-x / bri-gold | #202633 / #DFC58C | #8FBDF5 / #8C672E | Motif modular yang lebih berani atau brushed gold |
| bri-tokopedia | #202633 | #74D7A0 / #89BDF0 | Mosaik jalur pendek original; bukan salinan pola kartu resmi |
| bsi | #006D68 | #81D8C3 / #DCC287 | Geometri berlapis, ruang kosong elegan, aksen emas kecil |
| blu | #006B8D | #8AD9F0 | Lengkung transparan besar, gaya digital |
| jago | #C74918 | #FFD392 | Bentuk lengkung modular cerah |
| seabank | #B74219 | #F8BA84 | Garis ombak lebar dan bidang oranye bersih |
| cimb / ocbc | #AD253A | #F2B3BC | Motif bidang geometris yang berbeda antar provider |
| permata | #245C43 | #A6D8B8 | Kelopak geometris abstract |
| danamon / bank-neo | #C74918 / #DFC58C | #FFE0A7 / #987139 | Bentuk sunburst minimal / blok tabungan geometris |
| jenius | #006B8D | #C0E7F7 | Lingkaran terpotong dengan garis digital |
| superbank | #164A43 | #D8C65D / #9FD6BD | Dua jalur lengkung original; warna custom lama tetap berlaku |
| shopeepay | #C74918 | #FFD0B5 | Siluet kantong belanja abstrak, digital, tanpa chip |
| gopay | #006B8D | #8AD9F0 | Bidang dompet bertumpuk, digital |
| dana | #1858A0 | #A6D9FF | Kurva biru muda, digital, ruang teks lapang |
| ovo | #48268B | #B2A4E3 | Bentuk oval berlapis, digital |
| linkaja | #AD253A | #F4B2B6 | Potongan diagonal pendek, digital |
| flazz | #1858A0 | #9DD6FA | Pola pita horizontal original, e-money |
| mandiri-emoney | #DFC58C | #987139 | Blok melengkung emas, e-money |
| brizzi | #006B8D | #8AD9F0 | Grid garis melengkung, e-money |
| tapcash | #C74918 | #FFD392 / #08776D | Geometri modular, e-money |
| cash / cash-cream | #245C43 / #F1E5CC | #B4E2AF / #567047 | Ilustrasi uang/dompet, tanpa atribut kartu bank |
| other / ewallet-other / emoney-other / custom | #182D50 / #182D50 / #006D68 / #182D50 | #A8C9F3 | Fallback sesuai jenis, bukan satu kartu abu-abu untuk semuanya |

Katalog pada commit b6066c9 memiliki 45 preset dan 16 finish. Jangan menghapus atau mengubah ID yang sudah tersimpan. Palet per provider boleh mempunyai override warna dasar meskipun menggunakan finish yang sama; sesuaikan aturan foreground berdasarkan luminance agar kontras terjaga.

## 4. Komposisi halaman Dompet

### 4.1 Struktur mobile

1. Header ringkas: judul Dompet, Asisten, tambah dompet. Satu tombol tambah yang jelas; tidak perlu duplikasi tombol di header dan area saldo.
2. Total saldo: satu nominal dominan, jumlah dompet, kontrol sembunyikan.
3. Carousel kartu: sekitar 79–84% lebar area, dengan 6–12 px jarak. Kartu sebelah terlihat pada layar normal bila ada tetangga. Lebar dihitung dari constraints; tinggi berasal dari rasio kartu, bukan cap tinggi sembarang.
4. Label saldo dompet aktif dan indikator posisi ringkas.
5. Panel aktivitas yang bisa ditarik: judul, aksi Catat / Transfer / Rutin / Laporan / Desain, arus kas bulan ini, daftar transaksi terpilih. Tidak mengisi ruang kosong dengan KPI palsu.
6. Dock navy: ikon jelas, tombol Catat utama, label bila membantu. Safe area dan keyboard inset harus diperhitungkan.

Untuk layar 390 px, target lebar kartu sekitar 310–328 px dan tinggi 196–207 px. Pada layar 320 px, jangan memaksa layout desktop; jaga semua kontrol mudah ditekan. Panel boleh menggulir, tetapi jangan menutupi kartu saat posisi awal kecuali layar sangat pendek dan ada akses jelas untuk memulihkan panel.

### 4.2 Interaksi

| Interaksi | Implementasi target |
| --- | --- |
| Swipe | PageController dengan snapping, progress mengikuti posisi halaman secara kontinu |
| Kartu aktif | Skala 1.0; tetangga 0.94–0.97; offset vertikal 4–8 px |
| Parallax motif | Maksimum 4–8 px, clip di permukaan; tidak menggeser teks |
| Tap kartu tetangga | Pindah ke kartu tersebut |
| Tap kartu aktif | Buka detail dompet atau aksi desain yang jelas; jangan menciptakan sisi belakang kosong |
| Press feedback | Skala 0.985 atau perubahan tonal singkat, kembali normal saat dilepas |
| Haptic | Satu selection click ketika pilihan benar-benar berubah, bila platform mendukung |
| Panel | DraggableScrollableSheet + controller yang sama dengan scroll list; tap handle sebagai alternatif |
| Pengurangan animasi | Hormati MediaQuery.disableAnimationsOf; posisi tetap sinkron tanpa efek transform |

Durasi sasaran 150–280 ms. Tidak ada animasi looping. Jangan menambah dependensi animasi besar untuk efek sederhana. Jika flip atau tilt dipertimbangkan, itu opsional setelah swipe/drag stabil dan hanya untuk fungsi nyata; bukan syarat rilis.

## 5. Galeri dan editor kartu

Alur baru: Dompet → Tambah → kategori → cari provider → pilih gambar → preview → nama → simpan.

- Gunakan satu preview kartu yang tetap terlihat selama pemilihan jika tinggi layar memungkinkan. Saat keyboard muncul, prioritaskan input dan tombol simpan.
- Tab jenis: Bank, E-wallet, E-money, Tunai, Lainnya. Jangan mengubah jenis dompet lama hanya untuk mengganti artwork.
- Pencarian case-insensitive berdasarkan provider dan nama produk. Tampilkan jumlah hasil dan keadaan kosong yang jelas.
- Thumbnail memakai artwork dan rasio yang sama dengan carousel. Grid 2 kolom pada HP jika cukup lebar, 1 kolom pada layar sangat sempit, 3 kolom bila tersedia ruang.
- Tile pilihan menampilkan gambar, nama provider, label produk, dan border/check yang jelas. Tidak boleh mengandalkan warna saja.
- Setelah memilih preset, pakai finish default sesuai provider. Tampilkan finish yang bisa dipilih; jika kustomisasi membuat teks tidak terbaca, perbaiki warna teks/aksen.
- Nama dompet otomatis mengikuti provider hanya jika pengguna belum mengetik nama sendiri. Jangan menimpa nama kustom. Validasi panjang dan keunikan berdasarkan aturan repository.
- Simpan dengan satu aksi; state saving mencegah double tap. Jika gagal, pertahankan pilihan dan nama; jangan mengklaim perubahan berhasil.
- Edit dompet lama hanya mengubah tampilan. Preview dan produksi memakai editor dan galeri yang sama.

## 6. Data, penyimpanan, dan privasi

Model yang tersedia saat ini: Wallet(id, name, type, cardPreset, cardStyle). CardPreset memiliki id, issuer, label, finish, walletType.

- Pertahankan schema dan ID lama. Resolusi preset: preset valid yang tersimpan → inferensi provider dari nama yang jelas dan cocok dengan jenis → fallback berdasarkan jenis.
- Jika nama tidak cukup jelas, jangan menebak bank atau e-wallet yang berbeda.
- Persist hanya cardPreset/cardStyle saat restyling; transaksi masih merujuk pada nama dompet lama. Jangan rename otomatis, reset Firebase, atau mengubah saldo.
- Pemilihan carousel idealnya dilacak dengan wallet.id, bukan hanya indeks, sehingga penambahan/perubahan daftar tidak menukar riwayat dompet.
- Tidak meminta nomor kartu lengkap, tanggal berlaku, PIN, CVV, OTP, foto kartu, atau kredensial bank. Tidak ada kebutuhan membuat data dummy tersebut di produksi.
- Hide balance harus segera menyembunyikan nominal dan tidak meninggalkan nilai pada outgoing animation, semantics, preview kartu, chart, atau panel aktivitas. Jangan ubah data saat toggle privasi.
- NFC yang telah didukung tetap merupakan identifikasi kartu e-money, bukan kemampuan membayar/membaca saldo resmi. Desain kartu tidak mengaktifkan NFC.
- Tokopedia Card dalam katalog merupakan tampilan pencatatan. Jangan mengklaim limit kartu kredit, tagihan bank otomatis, atau perhitungan utang tanpa model yang sesuai.

## 7. Struktur implementasi Flutter

Pertahankan batas tanggung jawab berikut. Nama file baru dalam bagian ini merupakan **usulan**, bukan file yang sudah dibuat.

| File | Tanggung jawab |
| --- | --- |
| lib/features/wallets/domain/card_catalog.dart | Metadata preset dan resolusi ID/jenis/finish; tanpa Widget |
| lib/features/wallets/domain/wallet.dart | Model yang kompatibel dengan data lama |
| lib/features/wallets/presentation/bank_card_preview.dart | Layout kartu, teks, rasio, contrast, semantics |
| lib/features/wallets/presentation/card_artwork.dart | Painter motif provider original, clip, repaint bila input berubah |
| lib/features/wallets/presentation/card_finish.dart (usulan) | Token material, tekstur deterministik dan foreground contrast |
| lib/features/wallets/presentation/wallet_showcase.dart | Seleksi kartu, motion, saldo, sinkronisasi panel |
| lib/features/wallets/presentation/wallet_activity_panel.dart | Aksi dan aktivitas berdasarkan dompet aktif |
| lib/features/wallets/presentation/wallet_card_gallery.dart | Filter, search, thumbnail dan selection |
| lib/features/wallets/presentation/wallet_editor.dart | Live preview, state input, validasi dan save |
| lib/features/wallets/presentation/wallet_detail.dart | Detail dompet; bukan replica sisi belakang kartu |
| lib/features/finance/data/finance_repository.dart | Validasi dan penyimpanan preset/style, tanpa logika artwork |
| lib/preview/preview_shell.dart | Data contoh terisolasi, komponen production yang sama |

Gunakan Shadcn UI sebagai komponen kontrol: ShadButton, ShadInput dan komponen pemilihan yang didukung versi yang terpasang. CustomPainter/Canvas diperbolehkan untuk artwork; gunakan widget platform untuk kemampuan native. Hindari Row dengan Expanded tanpa batas lebar di dalam ShadButton. Jangan menyalin kartu ke file berbeda untuk tiap halaman. Gunakan RepaintBoundary untuk area berat jika profiling menunjukkan kebutuhan; jangan membuat texture/random baru setiap frame.

## 8. Acceptance criteria dan QA

Selesaikan setiap fase dengan bukti aktual, bukan hanya uraian konsep.

| Tes | Lulus apabila |
| --- | --- |
| Katalog | ID unik, semua kategori/finish valid, seluruh ID lama terbaca |
| Resolusi legacy | Dompet Tunai, BCA, ShopeePay, dan lainnya mendapat fallback/provider yang benar tanpa write otomatis |
| Artwork | BCA, Mandiri, BNI, BRI, BSI, Tokopedia, ShopeePay, GoPay, DANA dan OVO dapat dibedakan tanpa hanya mengandalkan warna |
| Rasio | Tidak stretch, blur, terpotong, atau terlalu kecil; konsisten carousel/thumbnail/detail |
| Carousel | Swipe/tap/keyboard mengubah wallet aktif, saldo dan aktivitas bersama; tidak salah pilihan ketika daftar berubah |
| Galeri | Search, tab, pilih, ganti finish, simpan, kembali bekerja; preview benar-benar berubah |
| Edit | Nama, tipe, saldo dan histori tidak berubah; preset tersimpan dan terbaca kembali |
| Privasi | Nominal tidak bocor saat hide balance atau selama transisi |
| Empty state | 0, 1, dan banyak dompet bekerja; tidak membuat data palsu |
| Responsif | 320×720, 360×780, 390×844, 430×932, tablet/desktop, keyboard, landscape, text scaling, light/dark, reduced motion |
| Kinerja | Profil Android/iOS, tidak ada jank berulang saat swipe; target animasi 60 fps pada perangkat yang mendukung |
| Stabilitas | Strict analyzer, widget/unit test, web build, screenshot Chrome aktual dan smoke test Android |

Workflow web yang sudah ada menghasilkan screenshot layar Dompet. Perluas pengambilan screenshot untuk galeri dan editor (misalnya pilih BSI, ShopeePay, dan Tokopedia Card), serta kondisi hide balance. Gunakan browser actual, bukan SVG contoh atau mockup terpisah. Screenshot harus diperiksa secara visual; CI hijau sendiri bukan tanda desain disetujui.

## 9. Urutan pengerjaan

1. Bekukan baseline yang lulus tes. Periksa masalah CI terbaru sebelum mengubah kode.
2. Buat sampel artwork BCA Xpresi, Mandiri Gold/Livin, BNI, BRI, BSI, Tokopedia dan ShopeePay. Review screenshot render actual terlebih dahulu.
3. Terapkan pola finish dan kontras ke provider lain tanpa mengganti ID.
4. Rapikan ukuran carousel, touch target, transisi, dan panel aktivitas; uji reduced motion.
5. Galeri/editor: periksa preview yang tetap terlihat, pencarian, pemilihan dan persistensi.
6. Jalankan tes, buat screenshot Chrome light/dark dan periksa hasilnya. Uji Android/iOS. Rilis APK hanya setelah gate lulus.

**Definition of done:** desain terbukti lebih realistis melalui render aplikasi, semua alur bekerja, tidak ada regresi data, dan pemilik proyek menerima hasil visual. Dokumen ini sendiri tidak dianggap menyelesaikan desain.

## 10. Implementasi tahap pertama

- `card_finish.dart` memisahkan material, grain deterministik, palet dan pemilihan foreground berdasarkan kontras luminance. Default BNI menggunakan off-white; swatch editor memakai warna aktual.
- `card_artwork.dart` menggambar motif provider original pada artboard 320 × 202; motif bergerak terbatas ketika carousel digeser, teks tetap pada posisi. Tidak memakai foto/nomor kartu atau kredensial.
- `bank_card_preview.dart` digunakan bersama oleh editor, galeri, carousel dan detail; dekorasi inlay abstrak hanya pada kartu fisik yang sesuai.
- Carousel mempertahankan rasio, memberi tap pada kartu tetangga, membuka detail kartu aktif, dan mencoba mempertahankan pilihan berdasarkan ID saat daftar berubah. Mode privasi tetap memblokir detail yang mengandung nominal.
- Preview lokal dapat langsung membuka editor preset melalui query `?gallery=bca-xpresi`, `?gallery=bsi`, atau ID preset lainnya. Workflow Chrome mengambil screenshot halaman dompet dan 11 preset prioritas dari editor asli.
- Pengujian kontras dan layout kartu ditambahkan. Status lulus, kualitas screenshot, kinerja pada HP dan penerimaan pemilik tetap perlu diverifikasi. Seluruh ID katalog tetap sama; tidak ada migrasi penyimpanan.

### Account display label
When an account display name is available, card faces show the user's own display name exactly as entered, with case preserved. The wallet alias remains the ledger key and is still visible in the selected balance and detail. Gallery thumbnails remain provider-only; all owned card faces may use that same profile label; if absent, use the wallet alias. The isolated demo uses Kahfi. Never imply the displayed name is an authenticated cardholder name or a bank-issued credential. No new database field or issuer information is needed.

### Pemilih dompet dan provider
Daftar dompet aktif dapat dicari berdasarkan nama, jenis dan provider, lalu membuka kartu yang sesuai tanpa menambah akun atau mengubah saldo. Superbank dan OVO muncul di data demo, bukan dibuat otomatis di akun produksi. Katalog dan pemilih dompet berbeda: katalog menambah/desain kartu, pemilih hanya memilih dompet yang sudah tersimpan.

### Maybank and editor refinement
Add `maybank` (Bank, Yellow) with a #F2C742 base and original charcoal folded bands, without official bank artwork. Keep all earlier IDs and finishes. The catalog now has 46 presets and 17 finishes. The demo includes Maybank; production creates it only on explicit save. The wallet carousel uses one frosted balance/selection rail, and its picker uses the same card renderer for thumbnails. Keep the selected preview on a navy display surface, put the horizontally scrollable color finishes before the searchable gallery, and retain compact activity spacing. Add Maybank to visual and persistence tests. The imagery remains illustrative, not connected to Maybank services.

### Responsive desktop composition and exact profile name
Do not force uppercase on the account display label. Preserve letter case exactly, with the wallet alias unchanged in the database. Use the mobile carousel and draggable panel on narrow screens. At available content width 840 px or more, use a two-column wallet workspace with a featured card, selectable wallet list and parallel activity. The navy atmosphere is confined to the featured area, not the entire desktop. Keep privacy state shared across layouts and use the same artwork renderer. The mobile selection rail uses a bounded single-line index control.
