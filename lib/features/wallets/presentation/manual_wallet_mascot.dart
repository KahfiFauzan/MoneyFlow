import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../shared/fintech_surface.dart';

/// Original MoneyFlow savings toy. Only the visible full-size card may
/// run a short entrance animation; thumbnails always use the resting pose.
class ManualWalletMascot extends StatefulWidget{
  const ManualWalletMascot({super.key,required this.base,this.animate=false});
  final Color base;
  final bool animate;
  @override State<ManualWalletMascot> createState()=>_ManualWalletMascotState();
}
class _ManualWalletMascotState extends State<ManualWalletMascot>
    with SingleTickerProviderStateMixin,WidgetsBindingObserver{
  late final AnimationController _motion=AnimationController(vsync:this,
    duration:const Duration(milliseconds:1250),value:1);
  bool _allowed=false,_foreground=true;
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state=WidgetsBinding.instance.lifecycleState;
    _foreground=state==null||state==AppLifecycleState.resumed;
  }
  void _sync(){
    final active=widget.animate&&GlassWorkspace.colorMotionEnabledOf(context)&&
      TickerMode.valuesOf(context).enabled&&(ModalRoute.of(context)?.isCurrent??true)&&
      !MediaQuery.disableAnimationsOf(context)&&!MediaQuery.highContrastOf(context)&&_foreground;
    if(active==_allowed)return;
    _allowed=active;
    if(active){
      _motion.forward(from:0);
    }else{
      _motion.stop();
      _motion.value=1;
    }
  }
  @override void didChangeDependencies(){super.didChangeDependencies();_sync();}
  @override void didUpdateWidget(covariant ManualWalletMascot oldWidget){super.didUpdateWidget(oldWidget);_sync();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    _foreground=state==AppLifecycleState.resumed;
    if(mounted)_sync();
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    _motion.dispose();super.dispose();
  }
  @override Widget build(BuildContext context)=>IgnorePointer(child:ExcludeSemantics(
    child:RepaintBoundary(child:CustomPaint(key:const ValueKey('manual-wallet-mascot'),
      painter:ManualMascotPainter(base:widget.base,progress:_motion)))));
}

/// A compact vector artboard, no bitmap, filter or asset fetch. Only this
/// painter changes during its entrance. The ledger text remains stationary.
class ManualMascotPainter extends CustomPainter{
  ManualMascotPainter({required this.base,required this.progress}):super(repaint:progress);
  final Color base;
  final Animation<double> progress;
  static const _line=Color(0xFF714852);
  static const _warm=Color(0xFFE5A0A2);
  static const _pale=Color(0xFFFCE4D8);
  static const _gold=Color(0xFFD49B3C);
  static const _goldLight=Color(0xFFFBE0A1);
  Paint _paint(Color c)=>Paint()..color=c;
  void _oval(Canvas c,Rect r,Color fill)=>c.drawOval(r,_paint(fill));
  void _round(Canvas c,Rect r,double radius,Color fill)=>c.drawRRect(
    RRect.fromRectAndRadius(r,Radius.circular(radius)),_paint(fill));
  void _stroke(Canvas c,Path p,Color color,double width)=>c.drawPath(p,Paint()
    ..color=color..style=PaintingStyle.stroke..strokeWidth=width..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);
  void _spark(Canvas c,double x,double y,double size,Color color){
    final p=Path()..moveTo(x,y-size)..quadraticBezierTo(x+size*.18,y-size*.18,x+size,y)
      ..quadraticBezierTo(x+size*.18,y+size*.18,x,y+size)
      ..quadraticBezierTo(x-size*.18,y+size*.18,x-size,y)
      ..quadraticBezierTo(x-size*.18,y-size*.18,x,y-size)..close();
    c.drawPath(p,_paint(color));
  }
  @override void paint(Canvas c,Size size){
    if(size.isEmpty)return;
    c.save();c.scale(size.width/105,size.height/108);
    final t=progress.value.clamp(0.0,1.0).toDouble();
    final drop=Curves.easeInCubic.transform((t/.56).clamp(0.0,1.0).toDouble());
    final settle=((t-.52)/.48).clamp(0.0,1.0).toDouble();
    final bob=-3.5*math.sin(settle*math.pi*2)*(1-settle);
    final light=base.computeLuminance()>.35;
    final halo=light?const Color(0xFFF9E8D4):const Color(0xFFB4CDE5);
    // Offset disc and soft grounding shadow, not a card-wide overlay.
    c.drawCircle(const Offset(57,60),39,_paint(halo.withValues(alpha:light ? .66 : .15)));
    c.drawCircle(const Offset(57,60),43,Paint()..style=PaintingStyle.stroke
      ..strokeWidth=.9..color=halo.withValues(alpha:light ? .80 : .37));
    _oval(c,const Rect.fromLTWH(16,91,79,9),const Color(0xFF28303C).withValues(alpha:.18));
    _spark(c,13,27,4,_goldLight);
    _spark(c,94,35,5,_goldLight);
    _spark(c,88,17,2.6,halo);
    // The falling coin disappears into the slot. The small resting coin
    // beside the toy stays visible in the static illustration.
    if(t<.56){
      c.save();c.translate(48,13+drop*31);
      final squash=.52+.48*math.cos(t*math.pi*3).abs();
      c.scale(squash,1);
      c.drawCircle(const Offset(1,2),9,_paint(_gold));
      c.drawCircle(Offset.zero,8.6,_paint(_goldLight));
      c.drawCircle(Offset.zero,5.8,Paint()..color=_gold..strokeWidth=1..style=PaintingStyle.stroke);
      c.restore();
    }
    c.save();c.translate(0,bob);
    // Tail, feet and the silhouette have warm darker edges like a small
    // enamel toy. Keep eyes and nostrils deliberately simple.
    _stroke(c,Path()..moveTo(24,67)..cubicTo(7,61,8,47,16,51)
      ..cubicTo(24,55,8,59,9,54),_line,2);
    _round(c,const Rect.fromLTWH(29,77,13,16),5,_warm);
    _round(c,const Rect.fromLTWH(68,78,12,15),5,_warm);
    final body=RRect.fromRectAndRadius(const Rect.fromLTWH(20,39,70,48),const Radius.circular(25));
    c.drawRRect(body,Paint()..shader=const LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[_pale,Color(0xFFF4C7C0),_warm]).createShader(body.outerRect));
    c.drawRRect(body,Paint()..color=_line.withValues(alpha:.78)..style=PaintingStyle.stroke..strokeWidth=1.45);
    final farEar=Path()..moveTo(66,45)..quadraticBezierTo(64,27,76,29)
      ..quadraticBezierTo(86,31,82,49)..close();
    c.drawPath(farEar,_paint(_warm));_stroke(c,farEar,_line,1.25);
    final ear=Path()..moveTo(52,45)..quadraticBezierTo(40,25,51,26)
      ..quadraticBezierTo(65,29,68,45)..close();
    c.drawPath(ear,_paint(_pale));_stroke(c,ear,_line,1.35);
    final inner=Path()..moveTo(52,40)..quadraticBezierTo(46,31,51,31)
      ..quadraticBezierTo(57,33,61,41)..close();
    c.drawPath(inner,_paint(_warm));
    _round(c,const Rect.fromLTWH(32,42,19,3.6),1.8,_line);
    _round(c,const Rect.fromLTWH(34,43,15,1.0),.5,const Color(0xFF432B35));
    _oval(c,const Rect.fromLTWH(79,57,21,19),const Color(0xFFF4B2B2));
    c.drawOval(const Rect.fromLTWH(79,57,21,19),Paint()
      ..color=_line..style=PaintingStyle.stroke..strokeWidth=1.3);
    c.drawCircle(const Offset(87,65.5),1.4,_paint(_line));
    c.drawCircle(const Offset(94,65.5),1.4,_paint(_line));
    final blink=t>.79&&t<.88;
    if(blink){
      _stroke(c,Path()..moveTo(69,54)..quadraticBezierTo(72,57,75,54),_line,1.65);
    }else{
      c.drawCircle(const Offset(72,54),2,_paint(_line));
      c.drawCircle(const Offset(72.5,53.4),.62,_paint(Colors.white));
    }
    _oval(c,const Rect.fromLTWH(64,62,8,4),const Color(0xFFDF909C).withValues(alpha:.7));
    _stroke(c,Path()..moveTo(27,60)..quadraticBezierTo(30,50,39,49),
      Colors.white.withValues(alpha:.62),2.2);
    c.restore();
    // A small stationary gold coin balances the toy at the lower right.
    c.drawCircle(const Offset(89,87),10,_paint(_gold));
    c.drawCircle(const Offset(87.5,85.5),9,_paint(_goldLight));
    c.drawCircle(const Offset(87.5,85.5),6.4,Paint()..color=_gold..strokeWidth=1..style=PaintingStyle.stroke);
    _stroke(c,Path()..moveTo(87.5,81.5)..lineTo(87.5,89.5),_gold,1.2);
    c.restore();
  }
  @override bool shouldRepaint(covariant ManualMascotPainter oldDelegate)=>
    oldDelegate.base!=base||oldDelegate.progress!=progress;
}
