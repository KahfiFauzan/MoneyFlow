import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../data/card_repository.dart';
import '../data/nfc_service.dart';
import '../domain/emoney_card.dart';

class CardsSection extends StatefulWidget {
  const CardsSection({super.key, required this.repository});
  final CardRepository repository;
  @override
  State<CardsSection> createState() => _CardsSectionState();
}
class _CardsSectionState extends State<CardsSection> {
  late final stream = widget.repository.watchCards();
  Future<void> edit([EmoneyCard? card]) async {
    await showDialog<void>(context: context, builder: (_) => _CardEditor(repository: widget.repository, card: card));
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
    SectionTitle('Kartu e-money', action: ShadButton.outline(onPressed: () => edit(), child: const Text('Tambah kartu'))),
    const SizedBox(height: 8),
    const Text('Saldo kartu dicatat terpisah agar tidak dihitung dua kali. NFC hanya mengenali tag; saldo diisi manual.'),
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
  const _CardEditor({required this.repository, this.card});
  final CardRepository repository;
  final EmoneyCard? card;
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
  String? error;
  @override
  void dispose() { if (scanning) { nfc.cancel().catchError((Object _) {}); } name.dispose(); amount.dispose(); super.dispose(); }
  Future<void> scan() async {
    setState(() { scanning = true; error = null; });
    try {
      final value = await nfc.scan();
      if (mounted) setState(() => fingerprint = value);
    } on PlatformException catch (e) {
      if (mounted) setState(() => error = e.message ?? 'Pemindaian gagal.');
    } catch (_) {
      if (mounted) setState(() => error = 'NFC tidak tersedia.');
    } finally { if (mounted) setState(() => scanning = false); }
  }
  Future<void> save() async {
    final balance = amount.text.trim().isEmpty ? null : parseRupiah(amount.text);
    if (name.text.trim().isEmpty || (amount.text.trim().isNotEmpty && balance == null)) {
      setState(() => error = 'Periksa nama dan nominal saldo.'); return;
    }
    setState(() { busy = true; error = null; });
    try {
      await widget.repository.save(id: widget.card?.id, name: name.text, issuer: issuer,
        balance: balance, fingerprint: fingerprint, balanceChanged: balance != widget.card?.balance);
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
          .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: busy ? null : (v) => setState(() => issuer = v ?? issuer)),
      const SizedBox(height: 12), ShadInput(controller: amount, keyboardType: TextInputType.number, placeholder: const Text('Saldo manual (opsional)')),
      const SizedBox(height: 16),
      if (nfc.supportedPlatform) ShadButton.outline(onPressed: busy ? null : scanning ? () => nfc.cancel() : scan,
        child: Text(scanning ? 'Batalkan pemindaian' : fingerprint != null ? 'Pindai ulang tag NFC' : 'Pindai tag NFC'))
      else const Text('NFC belum didukung pada platform ini. Gunakan pencatatan manual.'),
      if (scanning) const Text('Tempelkan kartu ke belakang ponsel.'),
      if (fingerprint != null) const Text('Tag terhubung. Saldo tidak dibaca dari kartu.'),
      if (fingerprint != null && !scanning) TextButton(onPressed: busy ? null : () => setState(() => fingerprint = null), child: const Text('Lepas tag')),
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]))),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy || scanning ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
  );
}
