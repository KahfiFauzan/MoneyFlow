import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';

Future<void> openWalletEditor(BuildContext context, {
  required Future<void> Function(Wallet) onSave, Wallet? existing,
}) async { await showShadDialog<void>(context: context,
  builder: (_) => _WalletEditor(onSave: onSave, existing: existing));
}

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
  Widget select(String label, Map<String, String> choices, String current, ValueChanged<String> onChange) =>
    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      IgnorePointer(ignoring: busy, child: ShadSelect<String>(
        key: ValueKey('$label-$current'), initialValue: current,
        options: choices.entries.map((entry) => ShadOption<String>(
          value: entry.key, child: Text(entry.value, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
        selectedOptionBuilder: (context, value) => Text(choices[value] ?? value,
          maxLines: 1, overflow: TextOverflow.ellipsis),
        onChanged: (value) {
          if (value != null && !busy) { onChange(value); }
        },
      )),
    ]);

  @override
  Widget build(BuildContext context) => ShadDialog(
    title: Text(widget.existing == null ? 'Tambah dompet' : 'Desain kartu bank'),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
    child: SizedBox(width: 340, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.existing == null) ...[
        ShadInput(controller: name, placeholder: const Text('Nama dompet'), onChanged: (_) => setState(() {})),
        const SizedBox(height: 12),
        select('Jenis', {for (final value in ['Tunai', 'Bank', 'E-wallet', 'E-money', 'Lainnya']) value: value},
          type, (value) => setState(() => type = value)),
      ],
      if (type == 'Bank') ...[
        const SizedBox(height: 16),
        select('Model kartu', {for (final card in CardCatalog.presets) card.id: '${card.issuer} · ${card.label}'},
          preset, (value) => setState(() { preset = value; style = CardCatalog.byId(value)!.finish; })),
        const SizedBox(height: 12),
        select('Warna / desain', {for (final value in CardCatalog.styles) value: value},
          style, (value) => setState(() => style = value)),
        const SizedBox(height: 14),
        BankCardPreview(name: name.text.isEmpty ? 'Dompet bank' : name.text, style: style, preset: CardCatalog.byId(preset)),
        const SizedBox(height: 8), const Text('Desain ilustratif, bukan kartu pembayaran. Tidak memerlukan nomor kartu, CVV atau PIN.'),
      ],
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ])),

  );
}
