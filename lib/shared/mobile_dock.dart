import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';
import 'flow_glyph.dart';

class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd, required this.onExplore, this.billsIndex});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd, onExplore;
  final int? billsIndex;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    final colors = ShadTheme.of(context).colorScheme;
    final more = selected != 0 && selected != 2 && selected != (billsIndex ?? 3);
    return SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 8),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 450),
        child: DecoratedBox(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          boxShadow: contrast ? null : [BoxShadow(color: Colors.black.withValues(alpha: dark ? .30 : .12),
            blurRadius: 20, offset: const Offset(0, 7))]),
          child: FrostedSurface(radius: 27, tintOpacity: .52, blurSigma: 20,
            padding: EdgeInsets.zero, child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(27),
                gradient: contrast ? null : LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: dark ? const [Color(0x665A8BC7),Color(0x181E2A46),Color(0x554D4786)]
                    : const [Color(0xCCFFFFFF),Color(0x33D6E6FC),Color(0x559FAEE6)]),
                border: Border.all(color: contrast ? colors.border
                  : dark ? const Color(0x807F9DC7) : const Color(0xCCFFFFFF))),
              child: Material(type: MaterialType.transparency, child: Row(children: [
                _DockItem(tr(context,'Beranda','Home'), FlowGlyphKind.home, selected == 0, () => onSelect(0)),
                _DockItem(tr(context,'Dompet','Wallets'), FlowGlyphKind.wallet, selected == 2, () => onSelect(2)),
                if(billsIndex != null)
                  _DockItem(tr(context,'Tagihan','Bills'), FlowGlyphKind.bills, selected == billsIndex, () => onSelect(billsIndex!))
                else _DockItem(tr(context,'Laporan','Reports'), FlowGlyphKind.reports, selected == 3, () => onSelect(3)),
                _DockItem(tr(context,'Jelajah','Explore'), FlowGlyphKind.explore, more, onExplore),
                const SizedBox(width: 4),
                Expanded(child: _RecordAction(onTap: onAdd)),
              ])),
            )),
        ),
      )),
    ));
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem(this.label, this.glyph, this.selected, this.onTap);
  final String label;
  final FlowGlyphKind glyph;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    final ink = selected ? c.primary : c.foreground.withValues(alpha: .80);
    return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(selected: selected, button: true, child: Tooltip(message: label,
        child: AnimatedContainer(duration: motionDuration(context, 210), curve: Curves.easeOutCubic,
          height: 61, decoration: BoxDecoration(
            color: selected && contrast ? c.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            gradient: selected && !contrast ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: dark ? const [Color(0x804D79B8),Color(0x664A4289)]
                : const [Color(0xFFDAE9FC),Color(0xFFE2DFF7)]) : null,
            border: Border.all(color: selected ? c.primary.withValues(alpha: .32) : Colors.transparent),
          ),
          child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              AnimatedScale(scale: selected ? 1.08 : 1, duration: motionDuration(context, 180),
                child: FlowGlyph(glyph, size: 25, color: ink, selected: selected)),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1,
                style: TextStyle(fontSize: 10.5, color: ink, fontWeight: selected ? FontWeight.w700 : FontWeight.w500))),
              const SizedBox(height: 4),
              AnimatedContainer(duration: motionDuration(context, 180), height: 2.5, width: selected ? 17 : 0,
                decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(4))),
            ]),
          ),
        ),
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    final ink = contrast ? c.primaryForeground : dark ? const Color(0xFF13284B) : const Color(0xFFF6F8FF);
    return Semantics(button: true, child: Tooltip(message: tr(context,'Catat transaksi','Record transaction'),
      child: Container(height: 61, decoration: BoxDecoration(
        color: c.primary, borderRadius: BorderRadius.circular(20),
        gradient: contrast ? null : LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: dark ? const [Color(0xFFD5F1FF),Color(0xFF91B9F5),Color(0xFFB5A6EF)]
            : const [Color(0xFF447CCE),Color(0xFF3B58B2),Color(0xFF6653A4)]),
        border: Border.all(color: contrast ? c.border : const Color(0x88FFFFFF)),
        boxShadow: contrast ? null : [BoxShadow(color: c.primary.withValues(alpha: .23), blurRadius: 10, offset: const Offset(0,3))],
      ), child: Material(type: MaterialType.transparency,
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            FlowGlyph(FlowGlyphKind.add, size: 26, color: ink),
            const SizedBox(height: 4),
            FittedBox(fit: BoxFit.scaleDown, child: Text(tr(context,'Catat','Record'),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ink))),
          ]),
        ),
      )),
    ));
  }
}
