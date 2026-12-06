import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../data/finance_repository.dart';
import '../domain/finance_entry.dart';
import '../../wallets/domain/wallet.dart';

Future<void> openTransactionEditor(BuildContext context, FinanceRepository repository,
    List<Wallet> wallets, {FinanceEntry? entry, bool transfer = false, String? initialWallet, DateTime? initialDate}) async {
  if (MediaQuery.sizeOf(context).width < 600) {
    await Navigator.of(context).push<void>(MaterialPageRoute(fullscreenDialog: true,
      builder: (_) => _TransactionEditor(repository: repository, wallets: wallets,
        entry: entry, transfer: transfer, initialWallet: initialWallet, initialDate: initialDate, fullScreen: true)));
  } else {
    await showDialog<void>(context: context, builder: (_) => _TransactionEditor(
      repository: repository, wallets: wallets, entry: entry, transfer: transfer, initialWallet: initialWallet, initialDate: initialDate));
  }
}
class _TransactionEditor extends StatefulWidget {
  const _TransactionEditor({required this.repository, required this.wallets, this.entry, required this.transfer, this.fullScreen = false, this.initialWallet, this.initialDate});
  final String? initialWallet;
  final DateTime? initialDate;
  final FinanceRepository repository;
  final List<Wallet> wallets;
  final FinanceEntry? entry;
  final bool transfer, fullScreen;
  @override
  State<_TransactionEditor> createState() => _TransactionEditorState();
}
class _TransactionEditorState extends State<_TransactionEditor> {
  late final title = TextEditingController(text: widget.entry?.title ?? '');
  late final amount = TextEditingController(text: widget.entry?.amount.abs().round().toString() ?? '');
  late bool income = widget.entry?.isIncome ?? false;
  late DateTime date = widget.entry?.date ?? widget.initialDate ?? DateTime.now();
  late final names = {...widget.wallets.map((e) => e.name), if (widget.entry != null) widget.entry!.wallet}.toList();
  late String wallet = widget.entry?.wallet ?? (names.contains(widget.initialWallet) ? widget.initialWallet! : names.isEmpty ? '' : names.first);
  String? target;
  late String category = widget.entry?.category ?? 'Makanan';
  bool busy = false;
  String? error;
  List<String> get categories => {...(income ? ['Gaji','Freelance','Hadiah','Lainnya'] :
    ['Makanan','Transportasi','Belanja','Tagihan','Hiburan','Kesehatan','Lainnya']), category}.toList();
  @override
  void dispose() { title.dispose(); amount.dispose(); super.dispose(); }
  Future<void> save() async {
    if (busy) return;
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
      if (mounted) { setState(() => busy = false); Navigator.pop(context); }
    } catch (e) {
      if (mounted) setState(() { error = 'Gagal menyimpan: ' + e.toString(); busy = false; });
    }
  }
  Widget dropdown(String label, List<String> choices, String? value, ValueChanged<String?> change) =>
    DropdownButtonFormField<String>(key: ValueKey(label + (value ?? '')), initialValue: choices.contains(value) ? value : null,
      decoration: InputDecoration(labelText: label), isExpanded: true,
      items: choices.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: busy ? null : change);
  String get heading => widget.transfer ? 'Transfer antar dompet' : widget.entry == null ? 'Tambah transaksi' : 'Ubah transaksi';
  Widget fields(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    if (!widget.transfer) ...[
      SegmentedButton<bool>(segments: const [
        ButtonSegment(value: false, label: Text('Pengeluaran')),
        ButtonSegment(value: true, label: Text('Pemasukan')),
      ], selected: {income}, onSelectionChanged: busy ? null : (v) => setState(() {
        income = v.first; category = income ? 'Gaji' : 'Makanan';
      })),
      const SizedBox(height: 24),
    ],
    Text('Nominal (Rp)', style: Theme.of(context).textTheme.labelLarge),
    const SizedBox(height: 8),
    TextField(controller: amount, enabled: !busy, keyboardType: TextInputType.number,
      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
      decoration: const InputDecoration(hintText: '0', prefixText: 'Rp ')),
    const SizedBox(height: 20),
    if (!widget.transfer) ...[
      Text('Judul transaksi', style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      ShadInput(controller: title, enabled: !busy, placeholder: const Text('Contoh: Makan siang')),
      const SizedBox(height: 20),
    ],
    dropdown(widget.transfer ? 'Dari dompet' : 'Dompet', names, wallet,
      (v) => setState(() { wallet = v ?? ''; if (target == wallet) target = null; })),
    const SizedBox(height: 16),
    if (widget.transfer) ...[
      dropdown('Ke dompet', names.where((n) => n != wallet).toList(), target, (v) => setState(() => target = v)),
      const SizedBox(height: 12),
      Text('Transfer hanya memindahkan catatan saldo di MoneyFlow.', style: Theme.of(context).textTheme.bodySmall),
    ] else ...[
      dropdown('Kategori', categories, category, (v) => setState(() => category = v ?? category)),
      const SizedBox(height: 8),
      ListTile(contentPadding: EdgeInsets.zero, title: const Text('Tanggal'),
        subtitle: Text(dateLabel(date)), trailing: const Icon(Icons.calendar_today_outlined),
        onTap: busy ? null : () async {
          final value = await showDatePicker(context: context, initialDate: date,
            firstDate: DateTime(1970), lastDate: DateTime(2100));
          if (mounted && value != null) setState(() => date = value);
        }),
    ],
    if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
      child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
  ]);
  Widget saveButton() => ShadButton(onPressed: busy ? null : save,
    child: Text(busy ? 'Menyimpan...' : 'Simpan transaksi'));
  @override
  Widget build(BuildContext context) {
    if (widget.fullScreen) {
      return PopScope(canPop: !busy, child: Scaffold(
        appBar: AppBar(title: Text(heading), leading: IconButton(
          tooltip: 'Batal', onPressed: busy ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close))),
        body: SafeArea(top: false, child: Column(children: [
          Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [fields(context)])),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.all(16), child: SizedBox(width: double.infinity, child: saveButton())),
        ])),
      ));
    }
    return PopScope(canPop: !busy, child: AlertDialog(title: Text(heading),
      content: SizedBox(width: 400, child: SingleChildScrollView(child: fields(context))),
      actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')), saveButton()],
    ));
  }
}
