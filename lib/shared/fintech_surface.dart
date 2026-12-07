import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show ValueNotifier, ValueListenable, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Restrained lighting for financial surfaces. No full-screen backdrop filters.
class NavyAtmosphere extends StatelessWidget {
  const NavyAtmosphere({super.key, required this.child, this.radius = 0});
  final Widget child;
  final double radius;
  static const base = Color(0xFF203142);

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Stack(children: [
      const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
        color: base,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF2B3D4B), base, Color(0xFF202830)],
          stops: [0, .53, 1]),
      ))),
      const Positioned.fill(child: IgnorePointer(child: DecoratedBox(
        decoration: BoxDecoration(gradient: RadialGradient(
          center: Alignment(.95, -.75), radius: .95,
          colors: [Color(0x147DA5C4), Color(0x007DA5C4)],
        )),
      ))),
      child,
    ]),
  );
}

/// Lightweight glass by default. Real bounded blur is opt-in on native
/// devices; the web uses the same tint, bevel and reflections without a filter.
class FrostedSurface extends StatelessWidget {
  const FrostedSurface({super.key, required this.child, this.radius = 22,
    this.navy = false, this.padding = EdgeInsets.zero, this.tintOpacity, this.blurSigma = 12,this.liquid=false,this.liveBlur=false});
  final Widget child;
  final double radius;
  final bool navy;
  final EdgeInsetsGeometry padding;
  final double? tintOpacity;
  final double blurSigma;
  final bool liquid,liveBlur;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final highContrast = MediaQuery.of(context).highContrast;
    final dark=Theme.of(context).brightness==Brightness.dark;
    final tint = navy && !dark ? const Color(0xFF233C54) : colors.card;
    final border = navy && !dark ? const Color(0xFF516D85) : colors.border;
    // BoxDecoration's gradient supplies the fill paint. Blend highlights
    // into the actual base color instead of letting clear stops expose text
    // and controls on the page behind this surface.
    final base=highContrast?tint:tint.withValues(alpha:tintOpacity??(navy ? .82 : .96));
    Color highlight(double alpha)=>Color.alphaBlend(Colors.white.withValues(alpha:alpha),base);
    final surface = DecoratedBox(decoration: BoxDecoration(
      color: highContrast ? base : null,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: highContrast ? border : liquid ? (dark ? colors.border : const Color(0xFFA3BCD3)).withValues(alpha:dark ? .95 : .65) : border.withValues(alpha:.65)),
      gradient: highContrast ? null : LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors: liquid ? [highlight(dark ? .085 : .32),highlight(dark ? .02 : .09),base] : [highlight(.04),base,highlight(.015)],
        stops:const [0,.48,1]),
    ), child: Padding(padding: padding, child: child));
    final glass=liquid&&!highContrast?CustomPaint(foregroundPainter:_GlassBevel(radius,dark),child:surface):surface;
    return ClipRRect(borderRadius:BorderRadius.circular(radius),
      child:liveBlur&&!kIsWeb&&!highContrast?BackdropFilter(
        filter:ui.ImageFilter.blur(sigmaX:blurSigma,sigmaY:blurSigma),child:glass):glass);
  }
}

 
/// Animated background, behind readable content and independent of widget layout.
class GlassWorkspace extends StatelessWidget {
  const GlassWorkspace({super.key, required this.child, this.animateColors = true});
  final Widget child;
  final bool animateColors;
  static bool colorMotionEnabledOf(BuildContext context)=>_AmbientColorScope.enabledOf(context);
  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    if (MediaQuery.highContrastOf(context)) {
      return _AmbientColorScope(enabled: false, child: ColoredBox(color: colors.background, child: child));
    }
    return _AmbientColorScope(enabled:animateColors,
      child:ColoredBox(color:colors.background,child:Stack(fit:StackFit.passthrough,children:[
        const Positioned.fill(child:IgnorePointer(child:RepaintBoundary(child:_GlassColorLayer(background:true)))),
        child,
      ])));
  }
}

class _AmbientColorScope extends InheritedWidget {
  const _AmbientColorScope({required this.enabled, required super.child});
  final bool enabled;
  static bool enabledOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_AmbientColorScope>()?.enabled ?? false;
  @override
  bool updateShouldNotify(_AmbientColorScope oldWidget) => enabled != oldWidget.enabled;
}

/// Clipped, sculpted glass with a cached static reflection. The ambient
/// workspace and selected wallet card carry the actual idle motion.
class GlassHero extends StatelessWidget {
  const GlassHero({super.key, required this.child, this.radius = 18,
    this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.highContrastOf(context);
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: Stack(
      fit: StackFit.passthrough, children: [
        if (!contrast) const Positioned.fill(child: IgnorePointer(child: RepaintBoundary(
          child: _GlassColorLayer(),
        ))),
        FrostedSurface(radius:radius,tintOpacity:.32,padding:padding,liquid:true,
          child: Material(type: MaterialType.transparency, child: child)),
      ],
    ));
  }
}

/// The controller changes only a CustomPainter repaint, not the widget tree.
/// Hidden pages, covered routes and backgrounded apps stop their controller.
class _GlassColorLayer extends StatefulWidget {
  const _GlassColorLayer({this.background=false});
  final bool background;
  @override
  State<_GlassColorLayer> createState() => _GlassColorLayerState();
}
class _GlassColorLayerState extends State<_GlassColorLayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _phase = AnimationController(
    vsync: this, duration: const Duration(seconds: 12), value: .12);
  final _paintPhase=ValueNotifier<double>(.12);
  bool _allowed = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _phase.addListener(_sample);
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    final currentRoute = ModalRoute.of(context)?.isCurrent ?? true;
    final enabled = _AmbientColorScope.enabledOf(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    _allowed = widget.background && active && currentRoute && enabled && !reducedMotion;
    _sync();
  }

  // Sample the slow ambient motion at about 20 paint updates per second.
  // Gesture feedback and scrolling continue on the normal frame clock.
  void _sample(){
    final sample=(_phase.value*240).floor()/240;
    if(_paintPhase.value!=sample)_paintPhase.value=sample;
  }

  void _sync() {
    if (_allowed && _foreground) {
      if (!_phase.isAnimating) { _phase.repeat(); }
    } else if (_phase.isAnimating) {
      _phase.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _phase.dispose();
    _paintPhase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: ValueKey(widget.background?'moneyflow-workspace-light':'moneyflow-ambient-colors'),
    painter:widget.background?_WorkspaceLightPainter(_paintPhase,Theme.of(context).brightness==Brightness.dark):_GlassReflection(_paintPhase,Theme.of(context).brightness==Brightness.dark));
}

/// Animated, clipped curved reflections. Paint only: ledger text remains static.
class _GlassReflection extends CustomPainter {
  _GlassReflection(this.phase,this.dark):super(repaint:phase);
  final ValueListenable<double> phase;
  final bool dark;
  @override void paint(Canvas canvas,Size size){
    if(size.isEmpty)return;
    final rect=Offset.zero&size;
    final w=size.width,h=size.height;
    final a=phase.value*2*math.pi;
    final drift=math.sin(a)*.10;
    canvas.drawRect(rect,Paint()..shader=LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:dark?const [Color(0xFF30475F),Color(0xFF15273E),Color(0xFF102038)]
        :const [Color(0xFFFDFEFF),Color(0xFFE6EFFB),Color(0xFFF1F6FD)],
      stops:const [0,.43,1]).createShader(rect));
    // Soft curved glass veil across the upper edge; no bright line behind numbers.
    final upper=Path()..moveTo(0,0)..lineTo(w,0)..lineTo(w,h*(.13+drift))
      ..cubicTo(w*.78,h*.10,w*.62,h*.46,w*.30,h*.24)
      ..quadraticBezierTo(w*.08,h*.14,0,h*.25)..close();
    canvas.drawPath(upper,Paint()..shader=LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:dark?const [Color(0x449FC4ED),Color(0x08749FD5),Color(0x005C9CFC)]
        :const [Color(0xE6FFFFFF),Color(0x60C4DCF7),Color(0x00A5CAF5)]).createShader(rect));
    final lower=Path()..moveTo(0,h)..lineTo(w,h)..lineTo(w,h*(.48-drift))
      ..cubicTo(w*.83,h*.70,w*.56,h*.67,w*.28,h*.92)
      ..quadraticBezierTo(w*.10,h*1.04,0,h*.88)..close();
    canvas.drawPath(lower,Paint()..shader=LinearGradient(
      begin:Alignment.bottomRight,end:Alignment.topLeft,
      colors:dark?const [Color(0x385A95E0),Color(0x0B89B6F5),Color(0x003C6EA8)]
        :const [Color(0x508DB7EE),Color(0x35D8E9FF),Color(0x00D8E9FF)]).createShader(rect));
    final arc=Path()..moveTo(w*.19,h*1.03)
      ..cubicTo(w*.50,h*.72,w*.78,h*.79,w*1.05,h*(.43-drift));
    canvas.drawPath(arc,Paint()..style=PaintingStyle.stroke..strokeWidth=5
      ..color=dark?const Color(0x153C83EC):const Color(0x197EA7DA));
    canvas.drawPath(arc,Paint()..style=PaintingStyle.stroke..strokeWidth=.9
      ..shader=LinearGradient(colors:dark?const [Color(0x007BB5FF),Color(0x709AC6FF),Color(0x007BB5FF)]
        :const [Color(0x00FFFFFF),Color(0xFFFFFFFF),Color(0x00FFFFFF)]).createShader(rect));
    canvas.drawRect(rect,Paint()..shader=RadialGradient(
      center:Alignment(.76*math.cos(a),-1),radius:1.1,
      colors:dark?const [Color(0x4283B8FF),Color(0x0083B8FF)]
        :const [Color(0x90FFFFFF),Color(0x00FFFFFF)]).createShader(rect));
  }
  @override bool shouldRepaint(covariant _GlassReflection oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.dark!=dark;
}

/// A bright, thin glass lip with an inset highlight; never overlays text
/// or intercepts the pointer. The rounded geometry matches the clipped blur.
class _GlassBevel extends CustomPainter{
  _GlassBevel(this.radius,this.dark);
  final double radius;
  final bool dark;
  @override void paint(Canvas canvas,Size size){
    if(size.width<3||size.height<3)return;
    final rect=Offset.zero&size;
    final outer=RRect.fromRectAndRadius(rect.deflate(.7),Radius.circular(radius));
    canvas.drawRRect(outer,Paint()..style=PaintingStyle.stroke..strokeWidth=1.35
      ..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:dark?const [Color(0xD1D7EBFF),Color(0x486E9AD3),Color(0x286B9FE1),Color(0xA178B5F7)]
          :const [Color(0xFFFFFFFF),Color(0xD1DDEAF8),Color(0x609BB7DA),Color(0xEFFFFFFF)],
        stops:const [0,.32,.66,1]).createShader(rect));
    final inner=RRect.fromRectAndRadius(rect.deflate(2.4),Radius.circular(math.max(0.0,radius-2.4)));
    canvas.drawRRect(inner,Paint()..style=PaintingStyle.stroke..strokeWidth=.7
      ..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
        colors:[Color(0x55FFFFFF),Color(0x00FFFFFF),Color(0x307DAFFF)]).createShader(rect));
  }
  @override bool shouldRepaint(covariant _GlassBevel oldDelegate)=>oldDelegate.radius!=radius||oldDelegate.dark!=dark;
}

/// Repeated content uses translucent edge lighting, with no live blur.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding = const EdgeInsets.all(15),
    this.radius = 18});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    return DecoratedBox(decoration: BoxDecoration(
      // Quiet surfaces keep the financial information more prominent than decoration.
      color:contrast?c.card:dark?c.card.withValues(alpha:.87):const Color(0xDFFFFFFF),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: contrast ? c.border : c.border.withValues(alpha: dark ? .36 : .60)),
    ), child: Material(type: MaterialType.transparency, borderRadius: BorderRadius.circular(radius),
      child: Padding(padding: padding, child: child)));
  }
}


/// A controlled reflection across actual card artwork, not a whole-screen glow.
/// Stops when a page is inactive, the app is backgrounded, or motion is disabled.
class CardLightSweep extends StatefulWidget {
  const CardLightSweep({super.key});
  @override State<CardLightSweep> createState()=>_CardLightSweepState();
}
class _CardLightSweepState extends State<CardLightSweep> with SingleTickerProviderStateMixin,WidgetsBindingObserver{
  late final AnimationController phase=AnimationController(vsync:this,duration:const Duration(seconds:7));
  final paintPhase=ValueNotifier<double>(0);
  bool allowed=false,foreground=true;
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    phase.addListener(_sample);
    final state=WidgetsBinding.instance.lifecycleState;
    foreground=state==null||state==AppLifecycleState.resumed;
  }
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    allowed=_AmbientColorScope.enabledOf(context)&&TickerMode.valuesOf(context).enabled&&
      (ModalRoute.of(context)?.isCurrent??true)&&!MediaQuery.disableAnimationsOf(context)&&!MediaQuery.highContrastOf(context);
    sync();
  }
  void _sample(){
    final value=(phase.value*210).floor()/210;
    if(paintPhase.value!=value)paintPhase.value=value;
  }
  void sync(){
    if(allowed&&foreground){if(!phase.isAnimating)phase.repeat();}
    else{phase.stop();}
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    foreground=state==AppLifecycleState.resumed;
    sync();
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);phase.dispose();paintPhase.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>RepaintBoundary(child:CustomPaint(
    key:const ValueKey('moneyflow-card-light-sweep'),painter:_CardLightPainter(paintPhase)));
}
class _CardLightPainter extends CustomPainter{
  _CardLightPainter(this.phase):super(repaint:phase);
  final ValueListenable<double> phase;
  @override void paint(Canvas canvas,Size size){
    if(size.isEmpty)return;
    final progress=phase.value;
    final rect=Offset.zero&size;
    final rim=RRect.fromRectAndRadius(rect.deflate(.9),const Radius.circular(19));
    canvas.drawRRect(rim,Paint()..style=PaintingStyle.stroke..strokeWidth=1.5
      ..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[Color(0x99FFFFFF),Color(0x16FFFFFF),Color(0x52FFFFFF)]).createShader(rect));
    // Leave a natural pause between passes; a steady diagonal specular reflection.
    if(progress>.72)return;
    final t=progress/.72;
    final x=size.width*(-.55+2.1*t);
    final half=size.width*.23;
    final paint=Paint()..shader=ui.Gradient.linear(
      Offset(x-half,size.height*.15),Offset(x+half,size.height*.85),
      [const Color(0x00FFFFFF),const Color(0x35FFFFFF),const Color(0x00FFFFFF)],[0,.5,1]);
    canvas.drawRect(Offset.zero&size,paint);
  }
  @override bool shouldRepaint(covariant _CardLightPainter oldDelegate)=>oldDelegate.phase!=phase;
}


/// Two broad, slowly drifting curved ribbons behind the workspace.
class _WorkspaceLightPainter extends CustomPainter{
  _WorkspaceLightPainter(this.phase,this.dark):super(repaint:phase);
  final ValueListenable<double> phase;
  final bool dark;
  @override void paint(Canvas canvas,Size size){
    if(size.isEmpty)return;
    final rect=Offset.zero&size;
    final angle=phase.value*2*math.pi;
    final w=size.width,h=size.height;
    final drift=math.sin(angle)*h*.065;
    canvas.drawRect(rect,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:dark?const [Color(0xFF0B1321),Color(0xFF101D30),Color(0xFF091321)]
        :const [Color(0xFFF8FBFF),Color(0xFFE9F1FC),Color(0xFFF6F9FE)]).createShader(rect));
    // Each path is a broad translucent veil, not an image or full-screen blur.
    for(var i=0;i<2;i++){
      final y=h*(.20+i*.55)+drift*(i==0?1:-1);
      final wave=Path()..moveTo(-w*.18,y+h*.20)
        ..cubicTo(w*.23,y+h*.11,w*.51,y-h*.12,w*1.12,y-h*.17)
        ..lineTo(w*1.12,y-h*.32)
        ..cubicTo(w*.60,y-h*.18,w*.21,y+h*.08,-w*.18,y+h*.15)..close();
      canvas.drawPath(wave,Paint()..shader=LinearGradient(
        begin:Alignment.bottomLeft,end:Alignment.topRight,
        colors:dark?const [Color(0x00396BA9),Color(0x2C376FAE),Color(0x063F7BCA),Color(0x003F7BCA)]
          :const [Color(0x00A6C6EC),Color(0x4590BAEF),Color(0x60FFFFFF),Color(0x00FFFFFF)],
        stops:const [0,.42,.74,1]).createShader(rect));
      final rim=Path()..moveTo(-w*.18,y+h*.20)
        ..cubicTo(w*.23,y+h*.11,w*.51,y-h*.12,w*1.12,y-h*.17);
      canvas.drawPath(rim,Paint()..style=PaintingStyle.stroke..strokeWidth=7
        ..color=dark?const Color(0x113B78D8):const Color(0x1AFFFFFF));
      canvas.drawPath(rim,Paint()..style=PaintingStyle.stroke..strokeWidth=1.15
        ..shader=LinearGradient(colors:dark?const [Color(0x004B8DFF),Color(0x477DAFFF),Color(0x004B8DFF)]
          :const [Color(0x00FFFFFF),Color(0xFFFFFFFF),Color(0x00FFFFFF)]).createShader(rect));
    }
    canvas.drawRect(rect,Paint()..shader=RadialGradient(
      center:Alignment(.85*math.cos(angle),-.75),radius:.8,
      colors:dark?const [Color(0x25447EC6),Color(0x00447EC6)]
        :const [Color(0x3289B7EF),Color(0x0089B7EF)]).createShader(rect));
  }
  @override bool shouldRepaint(covariant _WorkspaceLightPainter oldDelegate)=>oldDelegate.dark!=dark||oldDelegate.phase!=phase;
}
