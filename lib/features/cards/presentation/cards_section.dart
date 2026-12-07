import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../../shared/moneyflow_language.dart';
import 'nfc_intro.dart';
import '../data/card_repository.dart';
import '../data/nfc_service.dart';
import '../domain/emoney_card.dart';

Future<void> openEmoneyCards(BuildContext context, CardRepository repository) =>
  Navigator.of(context).push<void>(MaterialPageRoute(builder: (context) => Scaffold(
    appBar: AppBar(title: Text(tr(context,'NFC & kartu e-money','NFC & e-money cards'))),
    body: PageBody(children: [CardsSection(repository: repository)]),
  )));

class CardsSection extends StatefulWidget {
  const CardsSection({super.key, required this.repository});
  final CardRepository repository;
  @override
  State<CardsSection> createState() => _CardsSectionState();
}
class _CardsSectionState extends State<CardsSection> {
  late final stream = widget.repository.watchCards();
  Future<void> edit([EmoneyCard? card, bool startScan = false]) async {
    await showDialog<void>(context: context, builder: (_) => _CardEditor(repository: widget.repository, card: card, startScan: startScan));
  }
  Future<void> remove(EmoneyCard card) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus kartu?'), content: Text(card.name),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus'))]));
    if (ok != true || !mounted) return;
    try { await widget.repository.delete(card.id); }
    catch (_) { if (mounted) notify(context, 'Kartu gagal dihapus.'); }
  }
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    NfcIntro(onScan: const NfcService().supportedPlatform ? () => edit(null, true) : null, onAdd: () => edit()),
    SectionTitle(tr(context,'Kartu tersimpan','Saved cards'), action: ShadButton.outline(onPressed: () => edit(), child: Text(tr(context,'Tambah','Add')))),
    const SizedBox(height: 8),
    Text(tr(context,'Saldo kartu dicatat terpisah agar tidak dihitung dua kali.','Card balances are recorded separately to avoid double counting.')),
    const SizedBox(height: 12),
    StreamBuilder<List<EmoneyCard>>(stream: stream, builder: (context, snapshot) {
      if (snapshot.hasError) return const EmptyState('Data kartu gagal dimuat. Periksa koneksi dan izin Firestore.');
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final cards = snapshot.data!;
      if (cards.isEmpty) return const EmptyState('Belum ada kartu tersimpan.');
      return Column(children: [
        for (final card in cards) ...[
          Surface(child: Row(children: [
            const Icon(Icons.credit_card, size: 28), const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(card.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(card.issuer + (card.fingerprint == null ? '' : ' · Tag tertaut')),
              Text(card.observedAt == null ? 'Belum ada catatan saldo' : 'Dicatat ${dateLabel(card.observedAt!)}'),
              const SizedBox(height: 8),
              Text(card.balance == null ? 'Saldo belum diketahui' : idr(card.balance!), style: Theme.of(context).textTheme.titleMedium),
            ])),
            PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') { edit(card); } else { remove(card); } },
              itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Ubah / catat saldo')), PopupMenuItem(value: 'delete', child: Text('Hapus'))]),
          ])), const SizedBox(height: 10),
        ]
      ]);
    }),
  ]);
}
class _CardEditor extends StatefulWidget {
  const _CardEditor({required this.repository, this.card, this.startScan = false});
  final CardRepository repository;
  final EmoneyCard? card;
  final bool startScan;
  @override
  State<_CardEditor> createState() => _CardEditorState();
}
class _CardEditorState extends State<_CardEditor> {
  late final name = TextEditingController(text: widget.card?.name ?? '');
  late final amount = TextEditingController(text: widget.card?.balance?.toString() ?? '');
  late String issuer = widget.card?.issuer ?? 'Mandiri e-money';
  late String? fingerprint = widget.card?.fingerprint;
  final nfc = NfcService();
  bool busy = false, scanning = false, cancelling = false, nfcDisabled = false;
  NfcBalanceReading? reading;
  int scanGeneration = 0;
  String? error;
  @override
  void dispose() {
    if (scanning && !cancelling) { nfc.cancel().catchError((Object _) {}); }
    name.dispose();
    amount.dispose();
    super.dispose();
  }
  Future<void> cancelScan() async {
    if (cancelling) return;
    scanGeneration++;
    setState(() => cancelling = true);
    try {
      await nfc.cancel();
    } catch (_) {
      if (mounted) setState(() => error = tr(context,'Pemindaian belum dapat dihentikan. Coba lagi.','Could not stop the scan. Try again.'));
    } finally {
      if (mounted) setState(() { scanning = false; cancelling = false; });
    }
  }
  Future<void> openNfcSettings() async {
    try {
      await nfc.openSettings();
    } catch (_) {
      if (mounted) setState(() => error = tr(context,'Buka Pengaturan > Koneksi > NFC secara manual.','Open Settings > Connections > NFC manually.'));
    }
  }
  Future<void> scan({bool checkBalance = false}) async {
    if (scanning || cancelling || busy) { return; }
    if (checkBalance && !NfcService.balanceIssuers.contains(issuer)) {
      setState(() => error = tr(context,'Cek saldo otomatis belum tersedia untuk kartu ini.','Automatic balance reading is not available for this issuer.'));
      return;
    }
    final generation = ++scanGeneration;
    final english = MoneyFlowLanguage.maybeOf(context)?.english ?? false;
    setState(() { scanning = true; nfcDisabled = false; error = null; reading = null; });
    try {
      final status = await nfc.availability();
      if (!mounted || generation != scanGeneration) { return; }
      if (status != NfcAvailability.available) {
        setState(() { nfcDisabled = status == NfcAvailability.disabled; error = switch(status){
          NfcAvailability.disabled=>tr(context,'Aktifkan NFC di pengaturan Android.','Enable NFC in Android settings.'),
          NfcAvailability.bridgeUnavailable=>tr(context,'Komponen NFC native tidak terhubung. Pasang build perangkat yang terbaru.','Native NFC bridge unavailable. Install the latest device build.'),
          _ when defaultTargetPlatform==TargetPlatform.iOS=>tr(context,'Core NFC belum tersedia untuk aplikasi ini. IPA yang di-sign ulang perlu izin NFC dari provisioning Apple. Kamu masih bisa mencatat saldo manual.','Core NFC unavailable for this app. Re-signed IPAs need Apple NFC provisioning. Manual balance entry is available.'),
          _=>tr(context,'NFC tidak tersedia. Periksa dukungan perangkat.','NFC unavailable. Check device support.'),
        }; });
        return;
      }
      final result = checkBalance ? await nfc.readBalance(issuer: issuer, english: english) : null;
      final value = result?.fingerprint ?? await nfc.scan(english: english);
      if (!mounted || generation != scanGeneration) { return; }
      if (fingerprint != null && fingerprint != value) {
        setState(() => error = tr(context,'Kartu berbeda dari tag tersimpan.','This is not the saved card.'));
        return;
      }
      setState(() {
        fingerprint = value;
        if (result != null) {
          reading = result;
          amount.text = result.balance.toString();
        }
      });
      HapticFeedback.lightImpact();
    } on PlatformException catch (e) {
      if (mounted && generation == scanGeneration && e.code != 'CANCELLED') {
        setState(() {
          nfcDisabled = e.code == 'NFC_DISABLED';
          error = switch (e.code) {
            'TIMEOUT' => tr(context,'Belum ada kartu terbaca. Lepas casing tebal, tempelkan satu kartu, lalu coba lagi.','No card detected. Remove thick cases, hold one card near the reader and retry.'),
            'TAG_LOST' => tr(context,'Kartu terlepas saat dibaca. Tahan kartu di area NFC sampai selesai, lalu coba lagi.','Card connection lost. Hold the card still against the reader and retry.'),
            'NFC_IO' => tr(context,'Koneksi ke kartu terganggu. Jauhkan kartu lain dan coba lagi.','Card communication failed. Remove other cards and try again.'),
            'BUSY' => tr(context,'Sesi NFC sebelumnya belum selesai. Coba lagi.','The previous NFC session is still closing. Try again.'),
            'NFC_DISABLED' => tr(context,'Aktifkan NFC di pengaturan Android, lalu coba lagi.','Enable NFC in Android settings, then retry.'),
            'NFC_PERMISSION' => defaultTargetPlatform == TargetPlatform.iOS
              ? tr(context,'Profil signing Apple tidak mengizinkan NFC. Gunakan build dengan capability NFC yang valid.','Apple signing profile does not authorize NFC. Use a build with valid NFC capability.')
              : tr(context,'Akses NFC ditolak. Periksa pengaturan dan pasang APK terbaru.','NFC access was denied. Check settings and install the latest APK.'),
            'BALANCE_UNSUPPORTED' => tr(context,'Tag terdeteksi, tetapi saldo kartu ini belum didukung. Gunakan Tautkan tag saja atau catat saldo manual.','Tag detected, but this card balance is unsupported. Link the tag or enter the balance manually.'),
            'SCAN_FAILED' => tr(context,'Sesi pemindaian gagal dimulai. Coba tutup dan buka kembali halaman ini.','Could not start the reader session. Reopen this page and retry.'),
            _ => tr(context,'Tag tidak dapat dibaca. Coba kartu yang kompatibel.','Could not read tag. Try a compatible card.'),
          };
        });
      }
    } catch (_) {
      if (mounted && generation == scanGeneration) setState(() => error = tr(context,'Hasil NFC tidak valid atau layanan tidak tersedia. Saldo tidak diubah.','Invalid NFC result or unavailable service. Balance was not changed.'));
    } finally { if (mounted && generation == scanGeneration) setState(() => scanning = false); }
  }
  Future<void> save() async {
    final balance = amount.text.trim().isEmpty ? null : parseRupiah(amount.text);
    if (name.text.trim().isEmpty || (amount.text.trim().isNotEmpty && balance == null)) {
      setState(() => error = 'Periksa nama dan nominal saldo.'); return;
    }
    setState(() { busy = true; error = null; });
    try {
      await widget.repository.save(id: widget.card?.id, name: name.text, issuer: issuer,
        balance: balance, fingerprint: fingerprint, balanceChanged: reading != null || balance != widget.card?.balance);
      if (mounted) Navigator.pop(context);
    } catch (e) { if (mounted) setState(() { busy = false; error = e.toString(); }); }
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.card == null ? 'Tambah kartu e-money' : 'Ubah kartu'),
    content: SizedBox(width: 380, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (widget.startScan) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(tr(context,'Pilih penerbit kartu dahulu, kemudian mulai cek saldo atau tautkan tag.','Choose your card issuer first, then check balance or link its tag.'))),
      ShadInput(controller: name, enabled: !busy && !scanning, placeholder: const Text('Nama kartu')), const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: issuer, isExpanded: true, decoration: const InputDecoration(labelText: 'Penerbit'),
        items: {...['Mandiri e-money','BCA Flazz','BNI TapCash','BRI Brizzi','JakCard','Lainnya'], issuer}
          .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: busy || scanning || fingerprint != null ? null : (v) => setState(() { issuer = v ?? issuer; reading = null; error = null; })),
      const SizedBox(height: 12), ShadInput(controller: amount, keyboardType: TextInputType.number, enabled: !busy && !scanning,
        onChanged: (_) => setState(() => reading = null), placeholder: const Text('Saldo tercatat (opsional)')),
      const SizedBox(height: 16),
      if (nfc.supportedPlatform) ...[
        ShadButton(expands: true, onPressed: busy || cancelling ? null : scanning ? cancelScan
          : NfcService.balanceIssuers.contains(issuer) ? () => scan(checkBalance: true) : null,
          child: Text(cancelling ? 'Menghentikan...' : scanning ? 'Batalkan pemindaian' : 'Cek saldo via NFC')),
        if (!scanning) ShadButton.outline(expands:true,onPressed: busy ? null : () => scan(),
          child: const Text('Tautkan tag saja')),
        if (nfcDisabled && !scanning && defaultTargetPlatform == TargetPlatform.android)
          ShadButton.outline(expands: true, onPressed: busy ? null : openNfcSettings,
            child: Text(tr(context,'Buka pengaturan NFC','Open NFC settings'))),
        if (!NfcService.balanceIssuers.contains(issuer))
          const Text('Pembacaan saldo otomatis belum tersedia untuk penerbit ini.'),
      ] else const Text('NFC belum didukung pada platform ini. Gunakan pencatatan manual.'),
      if (reading != null) Padding(padding: const EdgeInsets.symmetric(vertical:12),child: Surface(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,children:[
          const Text('Saldo terbaca dari kartu'),
          Text(idr(reading!.balance),style: const TextStyle(fontSize:24,fontWeight:FontWeight.w700)),
          const Text('Pembacaan eksperimental. Bandingkan dengan aplikasi penerbit sebelum menyimpan.'),
        ]))),
      if (scanning) ...[
        const SizedBox(height: 10), const LinearProgressIndicator(),
        Text(defaultTargetPlatform == TargetPlatform.iOS
          ? tr(context,'Dekatkan kartu ke bagian atas iPhone dan tahan hingga selesai.','Hold the card near the top of your iPhone until finished.')
          : tr(context,'Tempelkan satu kartu di belakang ponsel. Tahan hingga selesai.','Hold one card against the back of the phone until finished.')),
      ],
      if (fingerprint != null && reading == null) Text(tr(context,'Tag dikenali. Ini bukan hasil pembacaan saldo.','Tag identified. This is not a balance reading.')),
      if (fingerprint != null && !scanning) TextButton(onPressed: busy ? null : () => setState(() {
        if (reading != null) amount.clear();
        fingerprint = null; reading = null; error = null;
      }), child: Text(tr(context,'Lepas tag untuk mengganti kartu/penerbit','Unlink tag to change card or issuer'))),
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]))),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy || scanning ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
  );
}
