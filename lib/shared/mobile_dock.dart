import 'package:material_ui/material_ui.dart';

class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF17243A);
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Material(
          color: navy, borderRadius: BorderRadius.circular(36),
          child: Padding(padding: const EdgeInsets.all(6), child: Row(children: [
            _DockItem(label: 'Beranda', icon: Icons.home_outlined,
              selected: selected == 0, onTap: () => onSelect(0)),
            _DockItem(label: 'Dompet', icon: Icons.account_balance_wallet_outlined,
              selected: selected == 2, onTap: () => onSelect(2)),
            Expanded(child: Center(child: Semantics(button: true, label: 'Catat transaksi',
              child: Tooltip(message: 'Catat transaksi', child: Material(
                color: const Color(0xFFBBD5FF), shape: const CircleBorder(),
                child: InkWell(customBorder: const CircleBorder(), onTap: onAdd,
                  child: const SizedBox(width: 52, height: 52,
                    child: Icon(Icons.add_rounded, color: navy, size: 29))),
              )),
            ))),
            _DockItem(label: 'Laporan', icon: Icons.pie_chart_outline,
              selected: selected == 3, onTap: () => onSelect(3)),
            _DockItem(label: 'Jelajah', icon: Icons.grid_view_rounded,
              selected: selected == 1 || selected == 4, onTap: onExplore),
          ])),
        ),
      )),
    ));
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(child: Semantics(
    button: true, selected: selected, label: label,
    child: Tooltip(message: label, child: InkWell(
      borderRadius: BorderRadius.circular(28), onTap: onTap,
      child: AnimatedContainer(duration: const Duration(milliseconds: 180),
        height: 52, margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5F7FC) : Colors.transparent,
          borderRadius: BorderRadius.circular(28)),
        child: Icon(icon, size: 23,
          color: selected ? const Color(0xFF17243A) : const Color(0xFFAAB6C8))),
    )),
  ));
}
