import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';
import 'flow_glyph.dart';

/// Symmetric navigation with a central record action, not a third route.
class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd});
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) {
    final c=ShadTheme.of(context).colorScheme;
    final contrast=MediaQuery.highContrastOf(context);
    final dark=Theme.of(context).brightness==Brightness.dark;
    final active=selected==0?0:selected==2?2:-1;
    return SafeArea(top:false,child:Padding(
      padding:const EdgeInsets.fromLTRB(16,5,16,8),
      child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:420),
        child:FrostedSurface(radius:24,tintOpacity:.86,blurSigma:20,
          padding:const EdgeInsets.symmetric(horizontal:5,vertical:4),
          child:SizedBox(height:54,child:LayoutBuilder(builder:(context,bounds){
            final slot=bounds.maxWidth/3;
            return Stack(children:[
              AnimatedPositioned(key:const ValueKey('dock-sliding-selection'),
                duration:motionDuration(context,300),curve:Curves.easeOutQuart,
                left:(active<0?0:active)*slot+4,width:slot-8,top:3,bottom:3,
                child:AnimatedOpacity(key:const ValueKey('dock-selection-opacity'),
                  opacity:active<0?0:1,duration:motionDuration(context,180),
                  child:DecoratedBox(decoration:BoxDecoration(
                    borderRadius:BorderRadius.circular(17),
                    color:contrast?c.primary:dark?const Color(0xFF344659):c.accent)))),
              Positioned.fill(child:Material(type:MaterialType.transparency,child:Row(children:[
                Expanded(child:_DockItem(label:tr(context,'Beranda','Home'),
                  glyph:FlowGlyphKind.home,selected:active==0,onTap:()=>onSelect(0))),
                Expanded(child:Center(child:_RecordAction(onTap:onAdd))),
                Expanded(child:_DockItem(label:tr(context,'Dompet','Wallets'),
                  glyph:FlowGlyphKind.wallet,selected:active==2,onTap:()=>onSelect(2))),
              ]))),
            ]);
          })),
        ),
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
          width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle,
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
