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
  bool busy = false, scanning = false;
  NfcBalanceReading? reading;
  int scanGeneration = 0;
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.startScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) { scan(checkBalance: true); } });
    }
  }
  @override
  void dispose() { if (scanning) { nfc.cancel().catchError((Object _) {}); } name.dispose(); amount.dispose(); super.dispose(); }
  Future<void> cancelScan() async {
    scanGeneration++;
    setState(() => scanning = false);
    try { await nfc.cancel(); } catch (_) {}
  }
  Future<void> scan({bool checkBalance = false}) async {
    if (scanning || busy) { return; }
    if (checkBalance && !NfcService.balanceIssuers.contains(issuer)) {
      setState(() => error = tr(context,'Cek saldo otomatis belum tersedia untuk kartu ini.','Automatic balance reading is not available for this issuer.'));
      return;
    }
    final generation = ++scanGeneration;
    final english = MoneyFlowLanguage.maybeOf(context)?.english ?? false;
    setState(() { scanning = true; error = null; reading = null; });
    try {
      final status = await nfc.availability();
      if (!mounted || generation != scanGeneration) { return; }
      if (status != NfcAvailability.available) {
        setState(() => error = switch(status){
          NfcAvailability.disabled=>tr(context,'Aktifkan NFC di pengaturan Android.','Enable NFC in Android settings.'),
          NfcAvailability.bridgeUnavailable=>tr(context,'Komponen NFC native tidak terhubung. Pasang build perangkat yang terbaru.','Native NFC bridge unavailable. Install the latest device build.'),
          _ when defaultTargetPlatform==TargetPlatform.iOS=>tr(context,'Core NFC belum tersedia untuk aplikasi ini. IPA yang di-sign ulang perlu izin NFC dari provisioning Apple. Kamu masih bisa mencatat saldo manual.','Core NFC unavailable for this app. Re-signed IPAs need Apple NFC provisioning. Manual balance entry is available.'),
          _=>tr(context,'NFC tidak tersedia. Periksa dukungan perangkat.','NFC unavailable. Check device support.'),
        });
        return;
      }
      final result = checkBalance ? await nfc.readBalance(issuer: issuer, english: english) : null;
      final value = result?.fingerprint ?? await nfc.scan(english: english);
      if (!mounted || generation != scanGeneration) { return; }
      if (widget.card?.fingerprint != null && widget.card!.fingerprint != value) {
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
    } on PlatformException catch (e) {
      if (mounted && generation == scanGeneration && e.code != 'CANCELLED') {
        setState(() => error = e.code == 'TIMEOUT'
          ? tr(context,'Waktu pemindaian habis. Coba lagi.','Scan timed out. Try again.')
          : e.code == 'NFC_PERMISSION'
            ? tr(context,'Izin NFC tidak disetujui profil signing Apple. Gunakan build dengan capability NFC yang valid.','Apple signing profile does not authorize NFC. Use a build with valid NFC capability.')
          : e.code == 'BALANCE_UNSUPPORTED'
            ? tr(context,'Saldo tidak dapat dibaca pada kartu ini. Tidak ada saldo yang diubah.','Balance could not be read. No balance was changed.')
            : tr(context,'Tag tidak dapat dibaca. Coba kartu yang kompatibel.','Could not read tag. Try a compatible card.'));
      }
    } catch (_) {
      if (mounted && generation == scanGeneration) setState(() => error = 'NFC tidak tersedia.');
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
      ShadInput(controller: name, placeholder: const Text('Nama kartu')), const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: issuer, isExpanded: true, decoration: const InputDecoration(labelText: 'Penerbit'),
        items: {...['Mandiri e-money','BCA Flazz','BNI TapCash','BRI Brizzi','JakCard','Lainnya'], issuer}
          .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: busy || scanning ? null : (v) => setState(() { issuer = v ?? issuer; reading = null; })),
      const SizedBox(height: 12), ShadInput(controller: amount, keyboardType: TextInputType.number, enabled: !busy && !scanning,
        onChanged: (_) => setState(() => reading = null), placeholder: const Text('Saldo tercatat (opsional)')),
      const SizedBox(height: 16),
      if (nfc.supportedPlatform) ...[
        ShadButton(expands: true, onPressed: busy ? null : scanning ? cancelScan
          : NfcService.balanceIssuers.contains(issuer) ? () => scan(checkBalance: true) : null,
          child: Text(scanning ? 'Batalkan pemindaian' : 'Cek saldo via NFC')),
        if (!scanning) ShadButton.outline(expands:true,onPressed: busy ? null : () => scan(),
          child: const Text('Tautkan tag saja')),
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
        Text(tr(context,'Dekatkan satu kartu ke area NFC ponsel.','Hold one card near the phone NFC reader.')),
      ],
      if (fingerprint != null && reading == null) Text(tr(context,'Tag dikenali. Ini bukan hasil pembacaan saldo.','Tag identified. This is not a balance reading.')),
      if (fingerprint != null && !scanning) TextButton(onPressed: busy ? null : () => setState(() { fingerprint = null; reading = null; }), child: const Text('Lepas tag')),
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]))),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy || scanning ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
  );
}
