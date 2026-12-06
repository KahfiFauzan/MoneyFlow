import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'fintech_surface.dart';
import 'moneyflow_language.dart';

class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore,this.billsIndex});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;
  final int? billsIndex;

  @override
  Widget build(BuildContext context) {
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: NavyAtmosphere(radius: 25, child: FrostedSurface(
          radius: 25, navy: true,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Row(children: [
              _DockItem(tr(context,'Beranda','Home'), Icons.home_outlined, selected == 0, () => onSelect(0)),
              _DockItem(tr(context,'Dompet','Wallets'), Icons.account_balance_wallet_outlined, selected == 2, () => onSelect(2)),
              if(billsIndex!=null) _DockItem(tr(context,'Tagihan','Bills'), Icons.receipt_long_outlined, selected==billsIndex,()=>onSelect(billsIndex!))
              else _DockItem(tr(context,'Laporan','Reports'), Icons.pie_chart_outline, selected == 3, () => onSelect(3)),
              _DockItem(tr(context,'Jelajah','More'), Icons.grid_view_rounded, selected!=0&&selected!=2&&(billsIndex==null?selected!=3:selected!=billsIndex), onExplore),
              const SizedBox(width: 5),
              SizedBox(width: 64, child: Tooltip(message: 'Catat transaksi',
                child: ShadButton(height: 52, expands: true, padding: EdgeInsets.zero,
                  backgroundColor: const Color(0xFF9AC8FF), foregroundColor: const Color(0xFF101C30),
                  onPressed: onAdd, child: const Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.add_rounded, size: 24),
                    Text('Catat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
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
    final ink = selected ? const Color(0xFFF4F7FF) : const Color(0xFFB3C2D7);
    return Expanded(child: Semantics(selected: selected, child: Tooltip(message: label,
      child: ShadButton.ghost(height: 56, expands: true, padding: EdgeInsets.zero,
        foregroundColor: ink,
        backgroundColor: Colors.transparent,
        onPressed: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 23),
          const SizedBox(height: 3),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: ink, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
          const SizedBox(height: 3),
          Container(height: 2, width: 15, decoration: BoxDecoration(
            color: selected ? const Color(0xFF9AC8FF) : Colors.transparent,
            borderRadius: BorderRadius.circular(2))),
        ])),
    )));
  }
}
