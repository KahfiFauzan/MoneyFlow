import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../domain/finance_entry.dart';
import '../domain/finance_summary.dart';
import '../domain/transaction_filters.dart';
import 'transaction_list.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key, required this.entries, required this.onAdd,
    required this.onEdit, required this.onDelete,this.walletNames=const []});
  final List<FinanceEntry> entries;
  final List<String> walletNames;
  final VoidCallback onAdd;
  final ValueChanged<FinanceEntry> onEdit, onDelete;
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}
class _TransactionsPageState extends State<TransactionsPage> {
  final search = TextEditingController();
  EntryKind kind = EntryKind.all;
  EntryPeriod period = EntryPeriod.all;
  String? wallet;
  static const kinds = {EntryKind.all:'Semua', EntryKind.income:'Masuk', EntryKind.expense:'Keluar', EntryKind.transfer:'Transfer'};
  static const periods = {EntryPeriod.all:'Semua tanggal', EntryPeriod.currentMonth:'Bulan ini',
    EntryPeriod.previousMonth:'Bulan lalu', EntryPeriod.lastSevenDays:'7 hari terakhir'};
  @override
  void dispose() { search.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final wallets = {...widget.walletNames,...widget.entries.map((e)=>e.wallet)}.where((s)=>s.isNotEmpty).toList()..sort();
    final selectedWallet = wallets.contains(wallet) ? wallet : null;
    final rows = TransactionFilters(query:search.text,kind:kind,period:period,wallet:selectedWallet).apply(widget.entries, now);
    final summary = FinanceSummary(rows,now:now);
    final scheme = ShadTheme.of(context).colorScheme;
    return PageBody(children: [
      SectionTitle('Transaksi', action: ShadButton(onPressed: widget.onAdd,
        child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add,size:17),SizedBox(width:4),Text('Tambah')]))),
      const SizedBox(height: 16),
      ShadInput(controller: search, placeholder: const Text('Cari judul, kategori, dompet'),
        onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: DropdownButtonFormField<EntryPeriod>(key: ValueKey(period), initialValue: period, isExpanded: true,
          decoration: const InputDecoration(labelText: 'Periode'),
          items: periods.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value,overflow:TextOverflow.ellipsis))).toList(),
          onChanged:(v)=>setState(()=>period=v??EntryPeriod.all))),
        const SizedBox(width: 8),
        Expanded(child: DropdownButtonFormField<String>(key: ValueKey(selectedWallet),
          initialValue: selectedWallet ?? '', isExpanded: true,
          decoration: const InputDecoration(labelText: 'Dompet'),
          items: [const DropdownMenuItem<String>(value:'',child:Text('Semua dompet')),
            for(final name in wallets) DropdownMenuItem<String>(value:name,child:Text(name,overflow:TextOverflow.ellipsis))],
          onChanged:(v)=>setState(()=>wallet=v==''?null:v))),
      ]),
      const SizedBox(height: 16),
      SingleChildScrollView(scrollDirection: Axis.horizontal,child: Row(children: [
        for(final option in kinds.entries) Padding(padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(label: Text(option.value), selected: kind==option.key, showCheckmark: false,
            selectedColor: scheme.accent, onSelected:(_)=>setState(()=>kind=option.key))),
      ])),
      const SizedBox(height: 14), const Divider(height: 1), const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Total(label:'Pemasukan',value:summary.income(rows))),
        Expanded(child: _Total(label:'Pengeluaran',value:summary.expense(rows))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Text('${rows.length} hasil',style:TextStyle(color:scheme.mutedForeground,fontSize:12))),
        if(search.text.isNotEmpty||kind!=EntryKind.all||period!=EntryPeriod.all||selectedWallet!=null)
          TextButton(onPressed:()=>setState((){search.clear();kind=EntryKind.all;period=EntryPeriod.all;wallet=null;}),
            child:const Text('Reset filter')),
      ]),
      TransactionList(entries:rows,groupByDate:true,onEdit:widget.onEdit,onDelete:widget.onDelete),
    ]);
  }
}
class _Total extends StatelessWidget {
  const _Total({required this.label,required this.value});
  final String label;
  final double value;
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(label,style:Theme.of(context).textTheme.bodySmall),
    const SizedBox(height:5),
    FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
      child:Text(idr(value),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600))),
  ]);
}
