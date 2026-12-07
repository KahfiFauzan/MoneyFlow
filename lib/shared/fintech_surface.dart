import 'dart:ui' as ui;
import 'dart:math' as math;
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

/// One bounded backdrop filter. Tint is sufficiently opaque for readable
/// controls; accessibility/high-contrast mode gets a solid surface.
class FrostedSurface extends StatelessWidget {
  const FrostedSurface({super.key, required this.child, this.radius = 22,
    this.navy = false, this.padding = EdgeInsets.zero, this.tintOpacity, this.blurSigma = 12,this.liquid=false});
  final Widget child;
  final double radius;
  final bool navy;
  final EdgeInsetsGeometry padding;
  final double? tintOpacity;
  final double blurSigma;
  final bool liquid;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final highContrast = MediaQuery.of(context).highContrast;
    final dark=Theme.of(context).brightness==Brightness.dark;
    final tint = navy && !dark ? const Color(0xFF233C54) : colors.card;
    final border = navy && !dark ? const Color(0xFF516D85) : colors.border;
    final surface = DecoratedBox(decoration: BoxDecoration(
      color: highContrast ? tint : tint.withValues(alpha: tintOpacity ?? (navy ? .80 : .92)),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: highContrast ? border : liquid ? (dark ? colors.border : const Color(0xFFA3BCD3)).withValues(alpha:dark ? .95 : .65) : border.withValues(alpha:.65)),
      gradient: highContrast ? null : LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors: liquid ? [Colors.white.withValues(alpha:dark ? .075 : .32),Colors.white.withValues(alpha:dark ? .025 : .09),Colors.transparent] : [Colors.white.withValues(alpha:.04),Colors.transparent,Colors.white.withValues(alpha:.015)],
        stops:const [0,.48,1]),
    ), child: Padding(padding: padding, child: child));
    return ClipRRect(borderRadius: BorderRadius.circular(radius),
      child: highContrast ? surface : BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma), child: surface));
  }
}

 
/// Animated background, behind readable content and independent of widget layout.
class GlassWorkspace extends StatelessWidget {
  const GlassWorkspace({super.key, required this.child, this.animateColors = true});
  final Widget child;
  final bool animateColors;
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

/// One clipped glass surface with slow chromatic lighting. Text and amounts
/// remain fixed; the animation paints only the background layer.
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
        FrostedSurface(navy: true, radius: radius, tintOpacity: .28, blurSigma: 5, padding: padding,liquid:true,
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
  bool _allowed = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    _allowed = active && currentRoute && enabled && !reducedMotion;
    _sync();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: ValueKey(widget.background?'moneyflow-workspace-light':'moneyflow-ambient-colors'),
    painter:widget.background?_WorkspaceLightPainter(_phase,Theme.of(context).brightness==Brightness.dark):_GlassReflection(_phase));
}

class _GlassReflection extends CustomPainter {
  _GlassReflection(this.phase) : super(repaint: phase);
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) { return; }
    final rect = Offset.zero & size;
    final angle = phase.value * math.pi * 2;
    // Restrained blue/steel lighting. No purple ribbon, neon or rainbow.
    final blend = (1 - math.cos(angle)) / 2;
    final drift = math.sin(angle) * .26;
    final top = Color.lerp(const Color(0xFF23598A),const Color(0xFF376783),blend)!;
    canvas.drawRect(rect,Paint()..shader=LinearGradient(
      begin: Alignment(-1+drift,-1),end:const Alignment(1,1),
      colors:[top,const Color(0xFF214769),const Color(0xFF17334E)],
      stops:const [0,.55,1],
    ).createShader(rect));
    final glow=Color.lerp(const Color(0x397DA8CA),const Color(0x278EADB9),blend)!;
    canvas.drawRect(rect,Paint()..shader=RadialGradient(
      center:Alignment(.65*math.sin(angle),-.75),
      radius:.88,colors:[glow,glow.withValues(alpha:0)],
    ).createShader(rect));
    // Engraved concentric lines, localized at the edge, like card artwork.
    // They move only with the existing slow light cycle, never over the text.
    final center=Offset(size.width*1.12,size.height*(-.12+drift*.20));
    final ink=Paint()..style=PaintingStyle.stroke..strokeWidth=1
      ..color=const Color(0x21DAECFA);
    for(var i=0;i<4;i++){
      canvas.drawCircle(center,size.width*(.22+i*.10),ink);
    }
  }

  @override
  bool shouldRepaint(covariant _GlassReflection oldDelegate) => oldDelegate.phase != phase;
}


/// Repeated content uses translucent edge lighting; expensive live blur
/// is reserved for heroes, dock, overlays and sidebar.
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
      color: contrast || dark ? c.card : const Color(0xF7FFFFFF),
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
  bool allowed=false,foreground=true;
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state=WidgetsBinding.instance.lifecycleState;
    foreground=state==null||state==AppLifecycleState.resumed;
  }
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    allowed=_AmbientColorScope.enabledOf(context)&&TickerMode.valuesOf(context).enabled&&
      (ModalRoute.of(context)?.isCurrent??true)&&!MediaQuery.disableAnimationsOf(context)&&!MediaQuery.highContrastOf(context);
    sync();
  }
  void sync(){
    if(allowed&&foreground){if(!phase.isAnimating)phase.repeat();}
    else{phase.stop();}
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    foreground=state==AppLifecycleState.resumed;
    sync();
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);phase.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>RepaintBoundary(child:CustomPaint(
    key:const ValueKey('moneyflow-card-light-sweep'),painter:_CardLightPainter(phase)));
}
class _CardLightPainter extends CustomPainter{
  _CardLightPainter(this.phase):super(repaint:phase);
  final Animation<double> phase;
  @override void paint(Canvas canvas,Size size){
    if(size.isEmpty)return;
    final progress=phase.value;
    // Leave a natural pause between passes; a steady diagonal specular reflection.
    if(progress>.72)return;
    final t=progress/.72;
    final x=size.width*(-.55+2.1*t);
    final half=size.width*.23;
    final paint=Paint()..shader=ui.Gradient.linear(
      Offset(x-half,size.height*.15),Offset(x+half,size.height*.85),
      [const Color(0x00FFFFFF),const Color(0x2BFFFFFF),const Color(0x00FFFFFF)],[0,.5,1]);
    canvas.drawRect(Offset.zero&size,paint);
  }
  @override bool shouldRepaint(covariant _CardLightPainter oldDelegate)=>oldDelegate.phase!=phase;
}


/// Slowly moving light pools; the background repaints without a full-screen
/// filter. The existing motion setting and lifecycle controller stop animation.
class _WorkspaceLightPainter extends CustomPainter{
  _WorkspaceLightPainter(this.phase,this.dark):super(repaint:phase);
  final Animation<double> phase;
  final bool dark;
  @override void paint(Canvas canvas,Size size){
    if(size.isEmpty)return;
    final rect=Offset.zero&size;
    final angle=phase.value*2*math.pi;
    final a=Alignment(.86*math.sin(angle),-.82+.19*math.cos(angle));
    final b=Alignment(-.95+.22*math.cos(angle),.70+.20*math.sin(angle));
    final blue=dark?const Color(0x28487BA8):const Color(0x305D9ED9);
    final steel=dark?const Color(0x20375B84):const Color(0x1C84BFDA);
    for(final (center,ink,radius) in [(a,blue,1.25),(b,steel,1.05)]){
      canvas.drawRect(rect,Paint()..shader=RadialGradient(center:center,radius:radius,
        colors:[ink,ink.withValues(alpha:0)]).createShader(rect));
    }
  }
  @override bool shouldRepaint(covariant _WorkspaceLightPainter oldDelegate)=>oldDelegate.dark!=dark||oldDelegate.phase!=phase;
}
