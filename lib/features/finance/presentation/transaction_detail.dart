import 'package:material_ui/material_ui.dart';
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
    showDragHandle:false,constraints:const BoxConstraints(maxWidth:520),
    backgroundColor:Colors.transparent,sheetAnimationStyle:sheetMotion(context),
    builder:(sheet){
      closed=ModalRoute.of<String>(sheet)?.completed;
      return FrostedSurface(radius:26,tintOpacity:.88,blurSigma:24,liquid:true,child:Material(type:MaterialType.transparency,child:SafeArea(top:false,child:Padding(
      padding:const EdgeInsets.fromLTRB(24,24,24,24),
      child: SingleChildScrollView(child: _Detail(entry: entry,
        canEdit:onEdit!=null&&!entry.isTransfer,canDelete:onDelete!=null)),
    ))));},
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
      Text(tr(context,'Detail transaksi','Transaction details'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 24),
      Text(entry.title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 6),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
        child: Text(idr(entry.amount), style: TextStyle(fontSize: 34, fontWeight: FontWeight.w600, color: color))),
      const SizedBox(height: 24), const Divider(height: 1),
      _DetailRow(tr(context,'Jenis','Type'), entry.isTransfer ? 'Transfer' : entry.isIncome ? tr(context,'Pemasukan','Income') : tr(context,'Pengeluaran','Expense')),
      _DetailRow(tr(context,'Tanggal','Date'), dateLabel(entry.date,english:MoneyFlowLanguage.maybeOf(context)?.english??false)),
      _DetailRow(tr(context,'Dompet','Wallet'), entry.wallet),
      _DetailRow(tr(context,'Kategori','Category'), categoryLabel(context,entry.category)),
      if (entry.isTransfer) Padding(padding:const EdgeInsets.only(top:12),child:Text(tr(context,
        'Transfer merupakan pemindahan catatan saldo antar dompet, bukan transaksi bank sungguhan.',
        'Transfers move recorded balances between wallets; no bank payment is initiated.'))),
      const SizedBox(height: 24),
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
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
      Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w500))),
    ]));
}
