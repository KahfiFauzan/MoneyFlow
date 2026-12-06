import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';
import 'wallet_detail.dart';

Future<void> addWalletDialog(BuildContext context, FinanceRepository repository, {Wallet? existing}) async {
  await showDialog<void>(context: context, builder: (_) => _WalletEditor(repository: repository, existing: existing));
}
class _WalletEditor extends StatefulWidget {
  const _WalletEditor({required this.repository, this.existing});
  final FinanceRepository repository;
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
    setState(() { busy = true; error = null; });
    try {
      if (widget.existing != null) {
        await widget.repository.updateWalletCard(widget.existing!, preset, style);
      } else {
        await widget.repository.addWallet(name.text, type, cardPreset: type == 'Bank' ? preset : null, cardStyle: type == 'Bank' ? style : null);
      }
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
class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key, required this.wallets, required this.summary, required this.onAdd, required this.onTransfer, required this.cards, this.onStyle});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onAdd, onTransfer;
  final ValueChanged<Wallet>? onStyle;
  final Widget cards;
  @override
  Widget build(BuildContext context) => PageBody(children: [
    SectionTitle('Dompet', action: ShadButton(onPressed: onAdd, child: const Text('Tambah'))),
    const SizedBox(height: 16),
    Text(idr(summary.balance), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600)),
    const Text('Total saldo tercatat'),
    const SizedBox(height: 16),
    Align(alignment: Alignment.centerLeft, child: ShadButton.outline(onPressed: wallets.length < 2 ? null : onTransfer,
      child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.swap_horiz, size: 18), SizedBox(width: 8), Text('Transfer antar dompet')]))),
    const SizedBox(height: 16),
    if (wallets.isEmpty) const EmptyState('Tambahkan dompet untuk mencatat transaksi.'),
    if (wallets.any((w) => w.type == 'Bank')) ...[
      const SectionTitle('Kartu bank'), const SizedBox(height: 12),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
        for (final wallet in wallets.where((w)=>w.type=='Bank')) Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SizedBox(width: 285, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            InkWell(onTap: () => openWalletDetail(context, wallet, summary,
                onStyle: onStyle == null ? null : () => onStyle!(wallet)),
              borderRadius: BorderRadius.circular(12),
              child: BankCardPreview(name: wallet.name, style: wallet.cardStyle ?? 'Blue',
                preset: CardCatalog.byId(wallet.cardPreset), balance: summary.walletBalance(wallet.name))),
            Align(alignment: Alignment.centerRight, child: ShadButton.ghost(
              onPressed: onStyle == null ? null : () => onStyle!(wallet), child: const Text('Ubah desain'))),
          ])),
        ),
      ])),
      const SizedBox(height: 12), const Divider(),
    ],
    const SectionTitle('Semua dompet'), const SizedBox(height: 8),
    for (final w in wallets) ...[
      ListTile(contentPadding: EdgeInsets.zero, leading: Icon(w.type == 'Bank' ? Icons.account_balance_outlined : Icons.account_balance_wallet_outlined),
        title: Text(w.name), subtitle: Text(w.type), trailing: Text(idr(summary.walletBalance(w.name)), style: const TextStyle(fontWeight: FontWeight.w600)),
        onTap: () => openWalletDetail(context, w, summary,
          onStyle: w.type == 'Bank' && onStyle != null ? () => onStyle!(w) : null)),
      const Divider(height: 1),
    ],
    const SizedBox(height: 32), cards,
  ]);
}
