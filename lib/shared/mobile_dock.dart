import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: DecoratedBox(
          decoration: BoxDecoration(color: colors.card,
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(28)),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Row(children: [
              _DockItem('Beranda', Icons.home_outlined, selected == 0, () => onSelect(0)),
              _DockItem('Dompet', Icons.account_balance_wallet_outlined, selected == 2, () => onSelect(2)),
              Expanded(child: Center(child: Tooltip(message: 'Catat transaksi',
                child: ShadButton(width: 46, height: 46, padding: EdgeInsets.zero,
                  onPressed: onAdd, child: const Icon(Icons.add_rounded, size: 25))))),
              _DockItem('Laporan', Icons.pie_chart_outline, selected == 3, () => onSelect(3)),
              _DockItem('Jelajah', Icons.grid_view_rounded, selected == 1 || selected >= 4, onExplore),
            ]),
          ),
        ),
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
    final colors = ShadTheme.of(context).colorScheme;
    final ink = selected ? colors.primary : colors.mutedForeground;
    return Expanded(child: Semantics(selected: selected, child: Tooltip(message: label,
      child: ShadButton.ghost(height: 52, padding: EdgeInsets.zero,
        foregroundColor: ink,
        backgroundColor: selected ? colors.accent : Colors.transparent,
        onPressed: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 21),
          const SizedBox(height: 3),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9, color: ink, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
        ])),
    )));
  }
}
