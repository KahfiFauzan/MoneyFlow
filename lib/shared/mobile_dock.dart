import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';

class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore,this.billsIndex});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;
  final int? billsIndex;

  @override
  Widget build(BuildContext context) {
    final colors=ShadTheme.of(context).colorScheme;
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: FrostedSurface(radius: 20, tintOpacity: .72,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Material(type: MaterialType.transparency,
          child: Row(children: [
              _DockItem(tr(context,'Beranda','Home'), Icons.home_outlined, selected == 0, () => onSelect(0)),
              _DockItem(tr(context,'Dompet','Wallets'), Icons.account_balance_wallet_outlined, selected == 2, () => onSelect(2)),
              if(billsIndex!=null) _DockItem(tr(context,'Tagihan','Bills'), Icons.receipt_long_outlined, selected==billsIndex,()=>onSelect(billsIndex!))
              else _DockItem(tr(context,'Laporan','Reports'), Icons.pie_chart_outline, selected == 3, () => onSelect(3)),
              _DockItem(tr(context,'Jelajah','More'), Icons.grid_view_rounded, selected!=0&&selected!=2&&(billsIndex==null?selected!=3:selected!=billsIndex), onExplore),
              const SizedBox(width: 5),
              SizedBox(width: 64, child: Tooltip(message: tr(context,'Catat transaksi','Record transaction'),
                child: ShadButton(height: 52, expands: true, padding: EdgeInsets.zero,
                  backgroundColor: colors.primary, foregroundColor: colors.primaryForeground,
                  onPressed: onAdd, child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.add_rounded, size: 24),
                    Text(tr(context,'Catat','Record'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  ])))),
            ]),
        )),
      )),
    ));
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem(this.label, this.icon, this.selected, this.onTap);
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors=ShadTheme.of(context).colorScheme;
    final ink = selected ? colors.primary : colors.mutedForeground;
    return Expanded(child: Semantics(selected: selected, child: Tooltip(message: label,
      child: ShadButton.ghost(height: 56, expands: true, padding: EdgeInsets.zero,
        foregroundColor: ink,
        backgroundColor: Colors.transparent,
        onPressed: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedScale(scale: selected ? 1.10 : 1.0,
            duration: motionDuration(context, 180), curve: Curves.easeOutCubic,
            child: Icon(icon, size: 23)),
          const SizedBox(height: 3),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: ink, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
          const SizedBox(height: 3),
          AnimatedContainer(duration: motionDuration(context, 180), curve: Curves.easeOutCubic,
            height: 2, width: selected ? 18 : 5, decoration: BoxDecoration(
            color: selected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(2))),
        ])),
    )));
  }
}
