import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/workspace_motion.dart';

/// Bounded opening illumination. Replay on route visibility and issuer change;
/// no endless idle ticker, full-screen filter, or animated layout.
class NfcAmbientStage extends StatefulWidget {
  const NfcAmbientStage({super.key,required this.accent,required this.child});
  final Color accent;
  final Widget child;
  @override State<NfcAmbientStage> createState()=>_NfcAmbientStageState();
}

class _NfcAmbientStageState extends State<NfcAmbientStage> with SingleTickerProviderStateMixin {
  late final phase=AnimationController(vsync:this,duration:const Duration(milliseconds:1800),value:1);
  bool visible=false,animate=false;
  @override
  void didChangeDependencies(){
    super.didChangeDependencies();
    final next=TickerMode.valuesOf(context).enabled&&(ModalRoute.of(context)?.isCurrent??true);
    final allowed=next&&!MediaQuery.disableAnimationsOf(context)&&!MediaQuery.highContrastOf(context);
    if(allowed&&(!visible||!animate)) {phase.forward(from:0);}
    else if(!allowed){phase.stop();phase.value=1;}
    visible=next;
    animate=allowed;
  }
  @override
  void didUpdateWidget(covariant NfcAmbientStage oldWidget){
    super.didUpdateWidget(oldWidget);
    if(animate&&oldWidget.accent!=widget.accent) phase.forward(from:0);
  }
  @override void dispose(){phase.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>FrostedSurface(radius:20,tintOpacity:.96,liquid:true,
    child:Stack(children:[
      if(!MediaQuery.highContrastOf(context))
        Positioned.fill(child:IgnorePointer(child:RepaintBoundary(child:CustomPaint(
          painter:_AmbientPainter(phase,widget.accent,Theme.of(context).brightness==Brightness.dark),
        )))),
      Padding(padding:const EdgeInsets.fromLTRB(14,18,14,16),child:widget.child),
    ]));
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.phase,this.accent,this.dark):super(repaint:phase);
  final Animation<double> phase;
  final Color accent;
  final bool dark;
  @override
  void paint(Canvas canvas,Size size){
    final t=Curves.easeOutCubic.transform(phase.value);
    final center=Offset(size.width*(.05+.88*t),size.height*(.06+.12*math.sin(t*math.pi)));
    final radius=math.max(size.width,size.height)*.7;
    final glow=Paint()..shader=RadialGradient(colors:[
      accent.withValues(alpha:dark ? .17 : .14),accent.withValues(alpha:0),
    ]).createShader(Rect.fromCircle(center:center,radius:radius));
    canvas.drawRect(Offset.zero&size,glow);
    final paint=Paint()..style=PaintingStyle.stroke..strokeWidth=1
      ..color=accent.withValues(alpha:dark ? .12 : .10);
    for(var i=0;i<3;i++){
      final d=i*24.0;
      canvas.drawPath(Path()..moveTo(size.width*.12+d,0)
        ..cubicTo(size.width*.96+d,size.height*.16,size.width*.34+d,size.height*.43,size.width+d,size.height*.62),paint);
    }
  }
  @override bool shouldRepaint(covariant _AmbientPainter old)=>old.accent!=accent||old.dark!=dark||old.phase!=phase;
}

/// Radar pulse represents an active session, not detection or percent complete.
/// It is removed immediately on cancellation/error/result, with no fake delay.
class NfcScanMotion extends StatefulWidget {
  const NfcScanMotion({super.key,required this.accent});
  final Color accent;
  @override State<NfcScanMotion> createState()=>_NfcScanMotionState();
}
class _NfcScanMotionState extends State<NfcScanMotion> with SingleTickerProviderStateMixin {
  late final phase=AnimationController(vsync:this,duration:const Duration(milliseconds:1450));
  @override
  void didChangeDependencies(){
    super.didChangeDependencies();
    final enabled=TickerMode.valuesOf(context).enabled&&!MediaQuery.disableAnimationsOf(context)&&!MediaQuery.highContrastOf(context);
    if(enabled&&!phase.isAnimating) phase.repeat();
    if(!enabled){phase.stop();phase.value=.4;}
  }
  @override void dispose(){phase.dispose();super.dispose();}
  @override
  Widget build(BuildContext context){
    final colors=Theme.of(context).colorScheme;
    final ink=Color.lerp(colors.primary,widget.accent,.25)!;
    return RepaintBoundary(child:SizedBox(height:108,child:Stack(alignment:Alignment.center,children:[
      Positioned.fill(child:CustomPaint(painter:_ScanPulse(phase,ink))),
      Container(width:58,height:58,decoration:BoxDecoration(
        color:colors.surface,borderRadius:BorderRadius.circular(18),
        border:Border.all(color:ink.withValues(alpha:.42)),
        boxShadow:[BoxShadow(color:ink.withValues(alpha:.13),blurRadius:10,offset:const Offset(0,3))]),
        child:Icon(Icons.contactless_outlined,color:ink,size:34)),
    ])));
  }
}
class _ScanPulse extends CustomPainter {
  _ScanPulse(this.phase,this.ink):super(repaint:phase);
  final Animation<double> phase;
  final Color ink;
  @override void paint(Canvas canvas,Size size){
    final center=size.center(Offset.zero);
    for(var i=0;i<3;i++){
      final t=(phase.value+i/3)%1;
      canvas.drawCircle(center,30+t*24,Paint()..style=PaintingStyle.stroke..strokeWidth=1.5
        ..color=ink.withValues(alpha:(1-t)*.43));
    }
  }
  @override bool shouldRepaint(covariant _ScanPulse old)=>old.ink!=ink||old.phase!=phase;
}

/// Only rendered after a validated NFC response. No delayed data persistence.
class NfcSuccessMotion extends StatelessWidget {
  const NfcSuccessMotion({super.key});
  @override Widget build(BuildContext context)=>TweenAnimationBuilder<double>(
    tween:Tween(begin:0,end:1),duration:motionDuration(context,340),curve:Curves.easeOutBack,
    builder:(context,value,child)=>Transform.scale(scale:.65+.35*value,child:child),
    child:Icon(Icons.check_circle_outline,color:Theme.of(context).colorScheme.primary,size:24),
  );
}
