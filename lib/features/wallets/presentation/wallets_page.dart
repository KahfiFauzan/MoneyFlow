import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';

Future<void> addWalletDialog(BuildContext context, FinanceRepository repository) async {
  await showDialog<void>(context: context, builder: (_) => _WalletEditor(repository: repository));
}
class _WalletEditor extends StatefulWidget {
  const _WalletEditor({required this.repository});
  final FinanceRepository repository;
  @override
  State<_WalletEditor> createState() => _WalletEditorState();
}
class _WalletEditorState extends State<_WalletEditor> {
  final name = TextEditingController();
  String type = 'Tunai';
  String? error;
  bool busy = false;
  @override
  void dispose() { name.dispose(); super.dispose(); }
  Future<void> save() async {
    setState(() { busy = true; error = null; });
    try {
      await widget.repository.addWallet(name.text, type);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() { busy = false; error = e.toString(); });
    }
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Tambah dompet'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      ShadInput(controller: name, placeholder: const Text('Nama dompet')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: type, decoration: const InputDecoration(labelText: 'Jenis'),
        items: ['Tunai','Bank','E-wallet','E-money','Lainnya'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: busy ? null : (v) => setState(() => type = v ?? type)),
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
  );
}
class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key, required this.wallets, required this.summary, required this.onAdd, required this.onTransfer, required this.cards});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onAdd, onTransfer;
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
    for (final w in wallets) ...[
      ListTile(contentPadding: EdgeInsets.zero, leading: Icon(w.type == 'Bank' ? Icons.account_balance_outlined : Icons.account_balance_wallet_outlined),
        title: Text(w.name), subtitle: Text(w.type), trailing: Text(idr(summary.walletBalance(w.name)), style: const TextStyle(fontWeight: FontWeight.w600))),
      const Divider(height: 1),
    ],
    const SizedBox(height: 32), cards,
  ]);
}
