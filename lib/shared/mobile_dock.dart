import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';
import 'flow_glyph.dart';

/// Symmetric navigation with a central record action, not a third route.
class MobileDock extends StatelessWidget {
  const MobileDock({super.key, required this.selected, required this.onSelect,
    required this.onAdd,required this.onExplore,required this.assistantIndex});
  final int selected,assistantIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd,onExplore;
  @override
  Widget build(BuildContext context) {
    final c=ShadTheme.of(context).colorScheme;
    final contrast=MediaQuery.highContrastOf(context);
    final active=selected==0?0:selected==2?1:selected==assistantIndex?4:-1;
    return SafeArea(top:false,child:Padding(
      padding:const EdgeInsets.fromLTRB(12,5,12,8),
      child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),
        child:FrostedSurface(radius:29,tintOpacity:.78,blurSigma:6,liquid:true,liveBlur:true,
          padding:const EdgeInsets.symmetric(horizontal:5,vertical:4),
          child:SizedBox(height:60,child:LayoutBuilder(builder:(context,bounds){
            final slot=bounds.maxWidth/5;
            return Stack(children:[
              AnimatedPositioned(key:const ValueKey('dock-sliding-selection'),
                duration:motionDuration(context,300),curve:Curves.easeOutQuart,
                left:(active<0?0:active)*slot+2,width:slot-4,top:3,bottom:3,
                child:AnimatedOpacity(key:const ValueKey('dock-selection-opacity'),
                  opacity:active<0?0:1,duration:motionDuration(context,180),
                  child:DecoratedBox(decoration:BoxDecoration(
                    borderRadius:BorderRadius.circular(17),
                    color:contrast?c.primary:c.accent.withValues(alpha:.78))))),
              Positioned.fill(child:Material(type:MaterialType.transparency,child:Row(children:[
                Expanded(child:_DockItem(label:tr(context,'Beranda','Home'),
                  glyph:FlowGlyphKind.home,selected:active==0,onTap:()=>onSelect(0))),
                Expanded(child:_DockItem(label:tr(context,'Dompet','Wallets'),
                  glyph:FlowGlyphKind.wallet,selected:active==1,onTap:()=>onSelect(2))),
                Expanded(child:Center(child:_RecordAction(onTap:onAdd))),
                Expanded(child:_DockItem(label:tr(context,'Jelajah','Explore'),
                  glyph:FlowGlyphKind.explore,selected:false,onTap:onExplore)),
                Expanded(child:_DockItem(label:tr(context,'Asisten','Assistant'),glyph:FlowGlyphKind.assistant,
                  selected:active==4,onTap:()=>onSelect(assistantIndex))),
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
            curve: Curves.easeOutCubic, child: FlowGlyph(glyph, size: 24, color: ink, selected: selected)),
          const SizedBox(height: 3),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: FittedBox(fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, style: TextStyle(fontSize: 11.5, height: 1.05, color: ink,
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
    final dark=Theme.of(context).brightness==Brightness.dark;
    final ink = dark&&!contrast?Colors.white:c.primaryForeground;
    return Semantics(button: true, child: Tooltip(message: tr(context,'Catat transaksi','Record transaction'),
      child: PressMotion(depth:.055,child: Material(color: Colors.transparent, shape: const CircleBorder(),
        child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: Container(
          width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle,
            color: c.primary,
            gradient: contrast ? null : LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:dark?const [Color(0xFFA3CAFF),Color(0xFF3A78C8),Color(0xFF214F9B)]:[Color.lerp(c.primary,Colors.white,.07)!,c.primary]),
            border: Border.all(color: c.primaryForeground.withValues(alpha:.12)),
            boxShadow: contrast ? null : [BoxShadow(color: Colors.black.withValues(alpha: .14),
              blurRadius: 8, offset: const Offset(0,3))]),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            FlowGlyph(FlowGlyphKind.add, size: 25, color: ink),
            const SizedBox(height: 2),
            Text(tr(context,'Catat','Record'), style: TextStyle(color: ink,
              fontWeight: FontWeight.w600, fontSize: 10, height: 1.05)),
          ]),
        )),
      )),
    ));
  }
}
