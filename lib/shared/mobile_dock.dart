import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';
import 'flow_glyph.dart';

/// Three compact destinations and a separate record action.
class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore, this.assistantIndex});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;
  final int? assistantIndex;
  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final contrast = MediaQuery.highContrastOf(context);
    final active = selected == assistantIndex ? -1 : selected == 0 ? 0 : selected == 2 ? 1 : 2;
    final items = [
      (tr(context,'Beranda','Home'), FlowGlyphKind.home, () => onSelect(0)),
      (tr(context,'Dompet','Wallets'), FlowGlyphKind.wallet, () => onSelect(2)),
      (tr(context,'Jelajah','Explore'), FlowGlyphKind.explore, onExplore),
    ];
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 7),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
        child: Row(children: [
          Expanded(child: FrostedSurface(radius: 26, tintOpacity: .82, blurSigma: 20,
            padding: const EdgeInsets.all(3), child: SizedBox(height: 50,
              child: LayoutBuilder(builder: (context, b) {
                final slot = b.maxWidth / items.length;
                return Stack(children: [
                  AnimatedPositioned(key: const ValueKey('dock-sliding-selection'),
                    duration: motionDuration(context, 330), curve: Curves.easeOutQuart,
                    left: (active<0?0:active) * slot + 2, width: slot - 4, top: 2, bottom: 2,
                    child: AnimatedOpacity(key:const ValueKey('dock-selection-opacity'),opacity:active<0?0:1,
                      duration:motionDuration(context,180),child:DecoratedBox(decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(21),
                      color: contrast ? c.primary : Theme.of(context).brightness==Brightness.dark ? const Color(0xFF3A5671) : c.accent,
                      border: Border.all(color: c.primary.withValues(alpha: contrast ? .65 : .18)),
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
    final ink = selected ? (MediaQuery.highContrastOf(context)?c.primaryForeground:c.primary) : c.foreground.withValues(alpha: .82);
    return Semantics(selected: selected, button: true, child: Tooltip(message: label,
      child: PressMotion(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(21),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedScale(scale: selected ? 1.11 : 1.0, duration: motionDuration(context, 190),
            curve: Curves.easeOutCubic, child: FlowGlyph(glyph, size: 22, color: ink, selected: selected)),
          const SizedBox(height: 3),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: FittedBox(fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, style: TextStyle(fontSize: 10.5, color: ink,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500)))),
        ]),
      )),
    ));
  }
}
class _RecordAction extends StatelessWidget {
  const _RecordAction({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final contrast = MediaQuery.highContrastOf(context);
    final ink = c.primaryForeground;
    return Semantics(button: true, child: Tooltip(message: tr(context,'Catat transaksi','Record transaction'),
      child: PressMotion(depth:.055,child: Material(color: Colors.transparent, shape: const CircleBorder(),
        child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: Container(
          width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle,
            color: c.primary,
            border: Border.all(color: c.primaryForeground.withValues(alpha:.12)),
            boxShadow: contrast ? null : [BoxShadow(color: Colors.black.withValues(alpha: .14),
              blurRadius: 8, offset: const Offset(0,3))]),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            FlowGlyph(FlowGlyphKind.add, size: 22, color: ink),
            const SizedBox(height: 2),
            Text(tr(context,'Catat','Record'), style: TextStyle(color: ink,
              fontWeight: FontWeight.w700, fontSize: 10)),
          ]),
        )),
      )),
    ));
  }
}
