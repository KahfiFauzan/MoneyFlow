import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/flow_glyph.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/workspace_motion.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/presentation/transaction_list.dart';

/// A real scrollable sheet, sharing the same scroll controller as its list.
class WalletActivityPanel extends StatelessWidget {
  const WalletActivityPanel({super.key, required this.controller,
    required this.title, required this.rows, required this.hidden,
    required this.actions, required this.onExpand, required this.monthIncome, required this.monthExpense, this.onDetail,
    this.onEdit, this.onDelete, this.extra,this.embedded=false,this.showFlow=false,this.previewLimit=8});

  final ScrollController controller;
  final String title;
  final List<FinanceEntry> rows;
  final bool hidden;
  final double monthIncome, monthExpense;
  final List<Widget> actions;
  final VoidCallback? onExpand;
  final VoidCallback? onDetail;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget? extra;
  final bool embedded,showFlow;
  final int previewLimit;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final content=<Widget>[
          if (onExpand != null) Center(child: Semantics(
            label: 'Perluas atau perkecil panel aktivitas',
            button: true,
            child: GestureDetector(
              onTap: onExpand,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(height: 24, width: 80, child: Center(
                child: Container(width: 36, height: 4,
                  decoration: BoxDecoration(color: colors.border,
                    borderRadius: BorderRadius.circular(3))),
              )),
            ),
          )),
          if (onExpand == null && !embedded) const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -.45))),
            if (onDetail != null)
              ShadButton.ghost(height: 38, padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: onDetail, child: const Text('Lihat semua')),
          ]),
          const SizedBox(height: 8),
          if (actions.isNotEmpty) ...[
            Row(children: actions),
            const SizedBox(height: 12),
          ],
          if (!hidden && (actions.isNotEmpty || showFlow)) ...[
            DecoratedBox(decoration: BoxDecoration(color: colors.muted.withValues(alpha: .42),
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(12)), child: Padding(padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Arus kas bulan ini', style: TextStyle(color: colors.mutedForeground,
                  fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: _Flow('Masuk', monthIncome, Icons.south_west_rounded)),
                  Container(width: 1, height: 34, color: colors.border),
                  const SizedBox(width: 12),
                  Expanded(child: _Flow('Keluar', monthExpense, Icons.north_east_rounded)),
                ]),
              ]))),
            const SizedBox(height: 16),
            Text('Transaksi terbaru', style: TextStyle(color: colors.mutedForeground, fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
          ],
          if (hidden)
            const Padding(padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Nominal dan aktivitas disembunyikan.', textAlign: TextAlign.center))
          else KeyedSubtree(key: ValueKey('$title-$hidden'),
              child: rows.isEmpty
                  ? Padding(padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(children: [
                        Icon(Icons.receipt_long_outlined, size: 30, color: colors.mutedForeground),
                        const SizedBox(height: 10),
                        Text('Belum ada aktivitas di dompet ini.', textAlign: TextAlign.center,
                          style: TextStyle(color: colors.mutedForeground)),
                      ]))
                  : TransactionList(entries: rows.take(previewLimit).toList(), onEdit: onEdit, onDelete: onDelete)),
          if (!hidden && extra != null) ...[
            const SizedBox(height: 18), const Divider(), const SizedBox(height: 12), extra!,
          ],
        ];
    if(embedded)return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:content);
    return Material(color:colors.card,clipBehavior:Clip.antiAlias,
      borderRadius:const BorderRadius.vertical(top:Radius.circular(24)),
      child:ListView(controller:controller,padding:const EdgeInsets.fromLTRB(16,0,16,24),children:content));
  }
}

class WalletQuickAction extends StatelessWidget {
  const WalletQuickAction(this.label, this.icon, this.onTap, {super.key, this.primary = false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Expanded(child: Column(children: [
      PressMotion(enabled:onTap!=null,child:Material(type:MaterialType.transparency,child:InkWell(
        onTap:onTap,borderRadius:BorderRadius.circular(14),child:SizedBox(width:56,height:56,
          child:FrostedSurface(radius:17,liquid:true,tintOpacity:.55,blurSigma:8,
            child:Center(child:FlowGlyph.fromMaterial(icon,size:26,
              color:onTap==null?colors.mutedForeground:colors.primary))))))),
      const SizedBox(height: 7),
      Padding(padding:const EdgeInsets.symmetric(horizontal:2),child:FittedBox(fit:BoxFit.scaleDown,
        child:Text(label,maxLines:1,style:TextStyle(fontSize:12,color:colors.foreground,fontWeight:FontWeight.w500)))),
    ]));
  }
}

class _Flow extends StatelessWidget {
  const _Flow(this.label, this.amount, this.icon);
  final String label;
  final double amount;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 13, color: colors.mutedForeground),
        const SizedBox(width: 4),
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: colors.mutedForeground, fontSize: 11))),
      ]),
      const SizedBox(height: 5),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
        child: Text(idr(amount), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
          fontFeatures: [ui.FontFeature.tabularFigures()]))),
    ]);
  }
}
