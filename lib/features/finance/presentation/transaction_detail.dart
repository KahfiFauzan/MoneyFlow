import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../core/app_theme.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../domain/finance_entry.dart';

Future<void> openTransactionDetail(BuildContext context, FinanceEntry entry, {
    ValueChanged<FinanceEntry>? onEdit, ValueChanged<FinanceEntry>? onDelete}) async {
  Future<String?>? closed;
  final action = await showModalBottomSheet<String>(
    context: context, isScrollControlled: true, useSafeArea: true,
    showDragHandle:false,constraints:const BoxConstraints(maxWidth:420),
    backgroundColor:Colors.transparent,
    barrierColor:const Color(0x99050B14),sheetAnimationStyle:sheetMotion(context),
    builder:(sheet){
      closed=ModalRoute.of<String>(sheet)?.completed;
      return Padding(padding:const EdgeInsets.symmetric(horizontal:10),
        child:ConstrainedBox(constraints:BoxConstraints(maxHeight:MediaQuery.sizeOf(sheet).height*.82),
          child:FrostedSurface(key:const ValueKey('transaction-detail-surface'),
            radius:24,tintOpacity:1,liquid:true,child:Material(type:MaterialType.transparency,
              child:SafeArea(top:false,child:SingleChildScrollView(
                padding:const EdgeInsets.fromLTRB(18,9,18,16),
                child:_Detail(entry:entry,canEdit:onEdit!=null&&!entry.isTransfer,canDelete:onDelete!=null),
              ))))));
    },
  );
  if(action!=null)await closed;
  if (!context.mounted) return;
  if (action == 'edit') onEdit?.call(entry);
  if (action == 'delete') onDelete?.call(entry);
}

class _Detail extends StatelessWidget {
  const _Detail({required this.entry, required this.canEdit, required this.canDelete});
  final FinanceEntry entry;
  final bool canEdit, canDelete;
  @override
  Widget build(BuildContext context) {
    final color = entry.isTransfer ? Theme.of(context).colorScheme.onSurface :
      entry.isIncome ? AppTheme.incomeColor(context) : AppTheme.expenseColor(context);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(child:Container(width:32,height:4,decoration:BoxDecoration(
        color:ShadTheme.of(context).colorScheme.mutedForeground.withValues(alpha:.45),
        borderRadius:BorderRadius.circular(3)))),
      const SizedBox(height:5),
      Row(children:[
        Expanded(child:Text(tr(context,'Detail transaksi','Transaction details'),
          style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600))),
        IconButton(key:const ValueKey('close-transaction-detail'),
          tooltip:tr(context,'Tutup','Close'),onPressed:()=>Navigator.pop(context),
          icon:const Icon(CupertinoIcons.xmark,size:18)),
      ]),
      const SizedBox(height:6),
      Text(entry.title,maxLines:3,overflow:TextOverflow.ellipsis,
        style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600)),
      const SizedBox(height:6),
      FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
        child:Text(idr(entry.amount),style:TextStyle(fontSize:28,fontWeight:FontWeight.w600,color:color))),
      const SizedBox(height:17),const Divider(height:1),
      _DetailRow(tr(context,'Jenis','Type'), entry.isTransfer ? 'Transfer' : entry.isIncome ? tr(context,'Pemasukan','Income') : tr(context,'Pengeluaran','Expense')),
      _DetailRow(tr(context,'Tanggal','Date'), dateLabel(entry.date,english:MoneyFlowLanguage.maybeOf(context)?.english??false)),
      _DetailRow(tr(context,'Dompet','Wallet'), entry.wallet),
      _DetailRow(tr(context,'Kategori','Category'), categoryLabel(context,entry.category)),
      if (entry.isTransfer) Padding(padding:const EdgeInsets.only(top:12),child:Text(tr(context,
        'Transfer merupakan pemindahan catatan saldo antar dompet, bukan transaksi bank sungguhan.',
        'Transfers move recorded balances between wallets; no bank payment is initiated.'))),
      const SizedBox(height: 16),
      if (canEdit) ShadButton(onPressed: () => Navigator.pop(context, 'edit'), child: Text(tr(context,'Ubah transaksi','Edit transaction'))),
      if (canDelete) TextButton(onPressed: () => Navigator.pop(context, 'delete'),
        child: Text(entry.isTransfer ? tr(context,'Hapus kedua sisi transfer','Delete both transfer entries') : tr(context,'Hapus transaksi','Delete transaction'),
          style: TextStyle(color: AppTheme.expenseColor(context)))),
    ]);
  }
}
class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(fontSize:13,color: Theme.of(context).colorScheme.onSurfaceVariant))),
      Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontSize:13,fontWeight: FontWeight.w500))),
    ]));
}
