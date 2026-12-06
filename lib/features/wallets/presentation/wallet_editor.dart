import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';

Future<void> openWalletEditor(BuildContext context, {
  required Future<void> Function(Wallet) onSave, Wallet? existing,
}) => showDialog<void>(context: context,
  builder: (_) => _WalletEditor(onSave: onSave, existing: existing));

class _WalletEditor extends StatefulWidget {
  const _WalletEditor({required this.onSave, this.existing});
  final Future<void> Function(Wallet) onSave;
  final Wallet? existing;
  @override
  State<_WalletEditor> createState() => _WalletEditorState();
}
class _WalletEditorState extends State<_WalletEditor> {
  late final name = TextEditingController(text: widget.existing?.name ?? '');
  late String type = widget.existing == null ? 'Tunai' : 'Bank';
  late String preset = CardCatalog.byId(widget.existing?.cardPreset)?.id ?? 'mandiri-livin';
  late String style = CardCatalog.styles.contains(widget.existing?.cardStyle) ? widget.existing!.cardStyle! : CardCatalog.byId(preset)!.finish;
  String? error;
  bool busy = false;
  @override
  void dispose() { name.dispose(); super.dispose(); }
  Future<void> save() async {
    if (busy) return;
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Masukkan nama dompet.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      await widget.onSave(Wallet(id: widget.existing?.id ?? '', name: name.text.trim(),
        type: type, cardPreset: type == 'Bank' ? preset : null,
        cardStyle: type == 'Bank' ? style : null));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() { busy = false; error = e.toString(); });
    }
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.existing == null ? 'Tambah dompet' : 'Desain kartu bank'),
    content: SizedBox(width: 390, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (widget.existing == null) ...[
        ShadInput(controller: name, placeholder: const Text('Nama dompet'), onChanged: (_) => setState(() {})),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: type, decoration: const InputDecoration(labelText: 'Jenis'),
          items: ['Tunai','Bank','E-wallet','E-money','Lainnya'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: busy ? null : (v) => setState(() => type = v ?? type)),
      ],
      if (type == 'Bank') ...[
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(initialValue: preset, isExpanded: true,
          decoration: const InputDecoration(labelText: 'Model kartu'),
          items: CardCatalog.presets.map((p) => DropdownMenuItem(value: p.id,
            child: Text('${p.issuer} · ${p.label}', maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: busy ? null : (v) => setState(() { preset = v ?? preset; style = CardCatalog.byId(preset)!.finish; })),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(key: ValueKey(style), initialValue: style,
          decoration: const InputDecoration(labelText: 'Warna / desain'),
          items: CardCatalog.styles.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: busy ? null : (v) => setState(() => style = v ?? style)),
        const SizedBox(height: 14),
        BankCardPreview(name: name.text.isEmpty ? 'Dompet bank' : name.text, style: style, preset: CardCatalog.byId(preset)),
        const SizedBox(height: 8), const Text('Desain ilustratif, bukan kartu pembayaran. Tidak memerlukan nomor kartu, CVV atau PIN.'),
      ],
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]))),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
  );
}
