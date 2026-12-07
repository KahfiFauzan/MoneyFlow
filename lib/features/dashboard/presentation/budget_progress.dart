import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import '../../../shared/moneyflow_language.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

class BudgetProgress extends StatelessWidget {
  const BudgetProgress({super.key, required this.spent, required this.budget, required this.onEdit, this.now, this.compact=false});
  final double spent;
  final int? budget;
  final VoidCallback onEdit;
  final DateTime? now;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final limit = budget;
    final configured = limit != null && limit > 0;
    final fraction = configured ? spent / limit : 0.0;
    final exceeded = configured && spent > limit;
    final ink = exceeded ? AppTheme.expenseColor(context) : colors.primary;
    final today = now ?? DateTime.now();
    final daysLeft = daysRemainingInMonth(today);
    if(compact) {
      return Material(color:colors.card,borderRadius:BorderRadius.circular(12),
      child:InkWell(onTap:onEdit,borderRadius:BorderRadius.circular(12),child:Container(
        decoration:BoxDecoration(border:Border.all(color:colors.border),borderRadius:BorderRadius.circular(12)),
        padding:const EdgeInsets.fromLTRB(12,10,12,10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Expanded(child:Text(tr(context,'Anggaran bulan ini','Monthly budget'),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600))),
            Text(configured?'${(fraction*100).round()}%':tr(context,'Atur','Set'),style:TextStyle(fontSize:12,color:ink,fontWeight:FontWeight.w600)),
            const SizedBox(width:5),Icon(CupertinoIcons.chevron_right,size:17,color:colors.mutedForeground),
          ]),
          if(configured)...[
            const SizedBox(height:7),ClipRRect(borderRadius:BorderRadius.circular(3),child:LinearProgressIndicator(
              value:fraction.clamp(0.0,1.0).toDouble(),minHeight:5,color:ink,backgroundColor:colors.muted)),
            const SizedBox(height:6),Wrap(spacing:8,runSpacing:2,children:[
              Text('${idr(spent)} / ${idr(limit)}',style:TextStyle(fontSize:11,color:colors.mutedForeground)),
              Text(exceeded?tr(context,'Melebihi batas','Over budget'):tr(context,'Sisa ${idr(limit-spent)}','Remaining ${idr(limit-spent)}'),style:TextStyle(fontSize:11,color:ink)),
              if(!exceeded)Text(tr(context,'${idr(dailyBudgetRemainder(limit,spent,today))}/hari','${idr(dailyBudgetRemainder(limit,spent,today))}/day'),style:TextStyle(fontSize:11,color:colors.mutedForeground)),
            ]),
          ],
        ]),
      )));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(tr(context,'Anggaran bulan ini','Monthly budget'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        ShadButton.ghost(onPressed: onEdit, height: 34, child: Text(configured ? tr(context,'Ubah','Edit') : tr(context,'Atur','Set'))),
      ]),
      if (!configured)
        Text(tr(context,'Tetapkan batas pengeluaran untuk bulan ini.','Set a spending limit for this month.'), style: TextStyle(fontSize: 13, color: colors.mutedForeground))
      else ...[
        const SizedBox(height: 2),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(idr(spent), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w600,
              fontFeatures: [ui.FontFeature.tabularFigures()])))),
          const SizedBox(width: 8),
          Flexible(child: Text('${(fraction * 100).round()}%', textAlign: TextAlign.end,
            style: TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 15,
              fontFeatures: const [ui.FontFeature.tabularFigures()]))),
        ]),
        const SizedBox(height: 4),
        Text(tr(context,'dari ${idr(limit)}','of ${idr(limit)}'), style: TextStyle(fontSize: 12, color: colors.mutedForeground,
          fontFeatures: const [ui.FontFeature.tabularFigures()])),
        const SizedBox(height: 9),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0).toDouble()),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
          builder: (context, value, _) => ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: value, minHeight: 7,
              backgroundColor: colors.muted, color: ink))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child:Text(exceeded ? tr(context,'Melebihi batas ${idr(spent - limit)}','Over by ${idr(spent - limit)}') : tr(context,'Sisa ${idr(limit - spent)}','Remaining ${idr(limit - spent)}'),
            style: TextStyle(fontSize: 12, color: exceeded ? ink : colors.mutedForeground,
              fontFeatures: const [ui.FontFeature.tabularFigures()]))),
          if (!exceeded) Flexible(child:Text(tr(context,'${idr(dailyBudgetRemainder(limit,spent,today))}/hari','${idr(dailyBudgetRemainder(limit,spent,today))}/day'),
            textAlign:TextAlign.end,style: TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:ink))),
        ]),
        if(!exceeded) Padding(padding:const EdgeInsets.only(top:4),child:Text(
          tr(context,'Rata-rata sisa anggaran untuk $daysLeft hari hingga akhir bulan.','Average remaining budget for $daysLeft days until month end.'),
          style:TextStyle(fontSize:11,color:colors.mutedForeground))),
      ],
    ]);
  }
}

/// Calendar-month estimate (including today), not a bank balance or advice.
int daysRemainingInMonth(DateTime now) =>
  DateTime.utc(now.year,now.month+1,0).day - now.day + 1;
int dailyBudgetRemainder(int limit,double spent,DateTime now) {
  if(limit<=0 || !spent.isFinite || spent>=limit) { return 0; }
  final remaining=limit-(spent<0?0:spent);
  return (remaining/daysRemainingInMonth(now)).floor();
}

Future<void> openBudgetEditor(BuildContext context, {required int? current,
    required Future<void> Function(int) onSave}) async {
  await showShadDialog<void>(context: context,
    builder: (_) => _BudgetEditor(current: current, onSave: onSave));
}

class _BudgetEditor extends StatefulWidget {
  const _BudgetEditor({required this.current, required this.onSave});
  final int? current;
  final Future<void> Function(int) onSave;
  @override
  State<_BudgetEditor> createState() => _BudgetEditorState();
}

class _BudgetEditorState extends State<_BudgetEditor> {
  late final controller = TextEditingController(text: widget.current?.toString() ?? '');
  bool busy = false;
  String? error;
  @override
  void dispose() { controller.dispose(); super.dispose(); }

  Future<void> save() async {
    if (busy) return;
    final amount = parseRupiah(controller.text);
    if (amount == null) {
      setState(() => error = 'Masukkan nominal rupiah yang valid.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      await widget.onSave(amount);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() { busy = false; error = 'Anggaran gagal disimpan. Coba lagi.'; });
    }
  }

  @override
  Widget build(BuildContext context) => ShadDialog(
    title: Text(tr(context,'Anggaran bulan ini','Monthly budget')),
    description: Text(tr(context,'Masukkan batas pengeluaran. Isi 0 untuk menghapus batas.','Enter a spending limit. Enter 0 to remove it.')),
    actions: [
      ShadButton.outline(enabled: !busy, onPressed: () => Navigator.pop(context), child: Text(tr(context,'Batal','Cancel'))),
      ShadButton(enabled: !busy, onPressed: save, child: Text(busy ? tr(context,'Menyimpan...','Saving...') : tr(context,'Simpan','Save'))),
    ],
    child: SizedBox(width: 320, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min, children: [
        ShadInput(controller: controller, enabled: !busy, keyboardType: TextInputType.number,
          placeholder: Text(tr(context,'Nominal Rp','Amount (Rp)'))),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text(error!, style: TextStyle(color: ShadTheme.of(context).colorScheme.destructive))),
      ])),
  );
}
