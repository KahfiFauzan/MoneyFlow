import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../data/finance_repository.dart';
import '../domain/finance_entry.dart';
import '../../wallets/domain/wallet.dart';

Future<void> openTransactionEditor(BuildContext context, FinanceRepository repository,
    List<Wallet> wallets, {FinanceEntry? entry, bool transfer = false}) async {
  await showDialog<void>(context: context, builder: (_) => _TransactionEditor(
    repository: repository, wallets: wallets, entry: entry, transfer: transfer));
}
class _TransactionEditor extends StatefulWidget {
  const _TransactionEditor({required this.repository, required this.wallets, this.entry, required this.transfer});
  final FinanceRepository repository;
  final List<Wallet> wallets;
  final FinanceEntry? entry;
  final bool transfer;
  @override
  State<_TransactionEditor> createState() => _TransactionEditorState();
}
class _TransactionEditorState extends State<_TransactionEditor> {
  late final title = TextEditingController(text: widget.entry?.title ?? '');
  late final amount = TextEditingController(text: widget.entry?.amount.abs().round().toString() ?? '');
  late bool income = widget.entry?.isIncome ?? false;
  late DateTime date = widget.entry?.date ?? DateTime.now();
  late final names = {...widget.wallets.map((e) => e.name), if (widget.entry != null) widget.entry!.wallet}.toList();
  late String wallet = widget.entry?.wallet ?? (names.isEmpty ? '' : names.first);
  String? target;
  late String category = widget.entry?.category ?? 'Makanan';
  bool busy = false;
  String? error;
  List<String> get categories => {...(income ? ['Gaji','Freelance','Hadiah','Lainnya'] :
    ['Makanan','Transportasi','Belanja','Tagihan','Hiburan','Kesehatan','Lainnya']), category}.toList();
  @override
  void dispose() { title.dispose(); amount.dispose(); super.dispose(); }
  Future<void> save() async {
    final n = parseRupiah(amount.text);
    if (n == null || n <= 0 || wallet.isEmpty || (widget.transfer ? target == null || target == wallet : title.text.trim().isEmpty)) {
      setState(() => error = 'Lengkapi data dan nominal yang valid.'); return;
    }
    setState(() { busy = true; error = null; });
    try {
      if (widget.transfer) {
        await widget.repository.transfer(from: wallet, to: target!, amount: n);
      } else {
        await widget.repository.saveEntry(id: widget.entry?.id, title: title.text,
          amount: income ? n : -n, category: category, wallet: wallet, date: date);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() { error = 'Gagal menyimpan: ' + e.toString(); busy = false; });
    }
  }
  Widget dropdown(String label, List<String> choices, String? value, ValueChanged<String?> change) =>
    DropdownButtonFormField<String>(initialValue: choices.contains(value) ? value : null,
      decoration: InputDecoration(labelText: label), isExpanded: true,
      items: choices.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: busy ? null : change);
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.transfer ? 'Transfer antar dompet' : widget.entry == null ? 'Tambah transaksi' : 'Ubah transaksi'),
    content: SizedBox(width: 400, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (!widget.transfer) ...[
        SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('Keluar')), ButtonSegment(value: true, label: Text('Masuk'))],
          selected: {income}, onSelectionChanged: busy ? null : (v) => setState(() { income = v.first; category = income ? 'Gaji' : 'Makanan'; })),
        const SizedBox(height: 12), ShadInput(controller: title, placeholder: const Text('Judul transaksi')), const SizedBox(height: 12),
      ],
      ShadInput(controller: amount, keyboardType: TextInputType.number, placeholder: const Text('Nominal Rp')),
      const SizedBox(height: 12), dropdown(widget.transfer ? 'Dari dompet' : 'Dompet', names, wallet, (v) => setState(() { wallet = v ?? ''; if (target == wallet) target = null; })),
      const SizedBox(height: 12),
      if (widget.transfer) dropdown('Ke dompet', names.where((n) => n != wallet).toList(), target, (v) => setState(() => target = v))
      else ...[dropdown('Kategori', categories, category, (v) => setState(() => category = v ?? category)),
        ListTile(contentPadding: EdgeInsets.zero, title: Text(dateLabel(date)), trailing: const Icon(Icons.calendar_today_outlined),
          onTap: busy ? null : () async {
            final value = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(1970), lastDate: DateTime(2100));
            if (mounted && value != null) setState(() => date = value);
          })],
      if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]))),
    actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))],
  );
}
