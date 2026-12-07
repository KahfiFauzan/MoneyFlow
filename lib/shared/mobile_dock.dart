import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';
import 'flow_glyph.dart';

/// One moving selection capsule, four destinations, separate record action.
class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore, this.billsIndex,this.assistantIndex});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;
  final int? billsIndex,assistantIndex;
  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    final active = selected == assistantIndex ? -1 : selected == 0 ? 0 : selected == 2 ? 1 : selected == (billsIndex ?? 3) ? 2 : 3;
    final items = [
      (tr(context,'Beranda','Home'), FlowGlyphKind.home, () => onSelect(0)),
      (tr(context,'Dompet','Wallets'), FlowGlyphKind.wallet, () => onSelect(2)),
      (billsIndex == null ? tr(context,'Laporan','Reports') : tr(context,'Tagihan','Bills'),
        billsIndex == null ? FlowGlyphKind.reports : FlowGlyphKind.bills, () => onSelect(billsIndex ?? 3)),
      (tr(context,'Jelajah','Explore'), FlowGlyphKind.explore, onExplore),
    ];
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 9),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480),
        child: Row(children: [
          Expanded(child: FrostedSurface(radius: 32, tintOpacity: .48, blurSigma: 22,
            padding: const EdgeInsets.all(5), child: SizedBox(height: 60,
              child: LayoutBuilder(builder: (context, b) {
                final slot = b.maxWidth / 4;
                return Stack(children: [
                  AnimatedPositioned(key: const ValueKey('dock-sliding-selection'),
                    duration: motionDuration(context, 280), curve: Curves.easeOutCubic,
                    left: (active<0?0:active) * slot + 2, width: slot - 4, top: 2, bottom: 2,
                    child: AnimatedOpacity(key:const ValueKey('dock-selection-opacity'),opacity:active<0?0:1,
                      duration:motionDuration(context,180),child:DecoratedBox(decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(27),
                      color: contrast ? c.accent : null,
                      gradient: contrast ? null : LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: dark ? const [Color(0xB44E709E),Color(0x80463F7A)]
                          : const [Color(0xFFE0ECFF),Color(0xFFE8E5F5)]),
                      border: Border.all(color: c.primary.withValues(alpha: .32)),
                    )))),
                  Positioned.fill(child: Material(type: MaterialType.transparency, child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(child: _DockItem(label: items[i].$1, glyph: items[i].$2,
                          selected: active == i, onTap: items[i].$3)),
                    ],
                  ))),
                ]);
              }),
            ),
          )),
          const SizedBox(width: 7),
          _RecordAction(onTap: onAdd),
        ]),
      )),
    ));
  }
}
class _DockItem extends StatelessWidget {
  const _DockItem({required this.label, required this.glyph, required this.selected, required this.onTap});
  final String label;
  final FlowGlyphKind glyph;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final ink = selected ? c.primary : c.foreground.withValues(alpha: .78);
    return Semantics(selected: selected, button: true, child: Tooltip(message: label,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(26),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedScale(scale: selected ? 1.11 : 1.0, duration: motionDuration(context, 190),
            curve: Curves.easeOutCubic, child: FlowGlyph(glyph, size: 24, color: ink, selected: selected)),
          const SizedBox(height: 5),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: FittedBox(fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, style: TextStyle(fontSize: 10.5, color: ink,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500)))),
        ]),
      ),
    ));
  }
}
class _RecordAction extends StatelessWidget {
  const _RecordAction({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    final ink = contrast ? c.primaryForeground : dark ? const Color(0xFF162C4A) : Colors.white;
    return Semantics(button: true, child: Tooltip(message: tr(context,'Catat transaksi','Record transaction'),
      child: Material(color: Colors.transparent, shape: const CircleBorder(),
        child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: Container(
          width: 62, height: 62, decoration: BoxDecoration(shape: BoxShape.circle,
            color: c.primary, gradient: contrast ? null : LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: dark ? const [Color(0xFFDAF0FF),Color(0xFF89B7F3)]
                : const [Color(0xFF467DCF),Color(0xFF3E55AD)]),
            border: Border.all(color: const Color(0x88FFFFFF)),
            boxShadow: contrast ? null : [BoxShadow(color: c.primary.withValues(alpha: .22),
              blurRadius: 12, offset: const Offset(0,4))]),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            FlowGlyph(FlowGlyphKind.add, size: 25, color: ink),
            const SizedBox(height: 2),
            Text(tr(context,'Catat','Record'), style: TextStyle(color: ink,
              fontWeight: FontWeight.w700, fontSize: 10)),
          ]),
        )),
      ),
    ));
  }
}
