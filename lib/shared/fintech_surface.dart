import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Restrained lighting for financial surfaces. No full-screen backdrop filters.
class NavyAtmosphere extends StatelessWidget {
  const NavyAtmosphere({super.key, required this.child, this.radius = 0});
  final Widget child;
  final double radius;
  static const base = Color(0xFF101C30);

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Stack(children: [
      const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
        color: base,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF19283D), base, Color(0xFF0F1928)],
          stops: [0, .53, 1]),
      ))),
      const Positioned.fill(child: IgnorePointer(child: DecoratedBox(
        decoration: BoxDecoration(gradient: RadialGradient(
          center: Alignment(.95, -.75), radius: .95,
          colors: [Color(0x183B82F6), Color(0x003B82F6)],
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
    this.navy = false, this.padding = EdgeInsets.zero, this.tintOpacity, this.blurSigma = 12});
  final Widget child;
  final double radius;
  final bool navy;
  final EdgeInsetsGeometry padding;
  final double? tintOpacity;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final highContrast = MediaQuery.of(context).highContrast;
    final tint = navy ? const Color(0xFF17283F) : colors.card;
    final border = navy ? const Color(0xFF3D506B) : colors.border;
    final surface = DecoratedBox(decoration: BoxDecoration(
      color: highContrast ? tint : tint.withValues(alpha: tintOpacity ?? (navy ? .80 : .92)),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: highContrast ? border : border.withValues(alpha:.65)),
      gradient: highContrast ? null : LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[Colors.white.withValues(alpha:.075),Colors.transparent,Colors.white.withValues(alpha:.025)],
        stops:const [0,.48,1]),
    ), child: Padding(padding: padding, child: child));
    return ClipRRect(borderRadius: BorderRadius.circular(radius),
      child: highContrast ? surface : BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma), child: surface));
  }
}

 
/// A static workspace backdrop; only the active glass hero may animate.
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _AmbientColorScope(enabled: animateColors, child: Stack(fit: StackFit.passthrough, children: [
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          gradient: RadialGradient(
            center: const Alignment(-.85, -.8), radius: 1.1,
            colors: [dark ? const Color(0xFF1E2E48) : const Color(0xFFE9F0F9), colors.background],
          ),
        ),
      ))),
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(
        decoration: BoxDecoration(gradient: RadialGradient(
          center: const Alignment(.95, .25), radius: .85,
          colors: [dark ? const Color(0x304F468A) : const Color(0x187A8BC6),
            const Color(0x007A8BC6)],
        )),
      ))),
      child,
    ]));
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
        FrostedSurface(navy: true, radius: radius, tintOpacity: .34, blurSigma: 18, padding: padding,
          child: Material(type: MaterialType.transparency, child: child)),
      ],
    ));
  }
}

/// The controller changes only a CustomPainter repaint, not the widget tree.
/// Hidden pages, covered routes and backgrounded apps stop their controller.
class _GlassColorLayer extends StatefulWidget {
  const _GlassColorLayer();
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
    key: const ValueKey('moneyflow-ambient-colors'), painter: _GlassReflection(_phase));
}

class _GlassReflection extends CustomPainter {
  _GlassReflection(this.phase) : super(repaint: phase);
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) { return; }
    final rect = Offset.zero & size;
    final angle = phase.value * math.pi * 2;
    final violet = (1 - math.cos(angle)) / 2;
    final teal = (1 + math.sin(angle)) / 2;
    final drift = math.sin(angle) * .28;
    final top = Color.lerp(const Color(0xFF245FA4), const Color(0xFF5D478D), violet)!;
    final bottom = Color.lerp(const Color(0xFF303C72), const Color(0xFF246E7F), teal)!;
    canvas.drawRect(rect, Paint()..shader = LinearGradient(
      begin: Alignment(-1 + drift, -1), end: Alignment(1 - drift, 1),
      colors: [top, const Color(0xFF23324F), bottom],
      stops: const [0, .48, 1],
    ).createShader(rect));

    // A wide, softly moving color pool rather than a saturated neon outline.
    final glow = Color.lerp(const Color(0x886AABEF), const Color(0x889E80E0), violet)!;
    canvas.drawRect(rect, Paint()..shader = RadialGradient(
      center: Alignment(.65 * math.sin(angle), -.6 * math.cos(angle)),
      radius: .85,
      colors: [glow, glow.withValues(alpha: 0)],
    ).createShader(rect));

    final w = size.width, h = size.height;
    final shift = drift * w;
    final ribbon = Path()
      ..moveTo(w * .48 + shift, h * 1.14)
      ..cubicTo(w * .86 + shift, h * .70, w * .57 + shift, h * .37, w * 1.07 + shift, -h * .16)
      ..lineTo(w * 1.29 + shift, -h * .16)
      ..cubicTo(w * .81 + shift, h * .49, w * 1.02 + shift, h * .80, w * .69 + shift, h * 1.14)
      ..close();
    final reflection = Color.lerp(const Color(0xAA93D8E2), const Color(0xAAADA0EE), violet)!;
    canvas.drawPath(ribbon, Paint()..shader = LinearGradient(
      begin: Alignment.topRight, end: Alignment.bottomLeft,
      colors: [reflection, reflection.withValues(alpha: .25), reflection.withValues(alpha: .04)],
    ).createShader(rect));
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
      color: contrast ? c.card : dark ? const Color(0xE51A2639) : const Color(0xF7FFFFFF),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: contrast ? c.border : c.border.withValues(alpha: dark ? .48 : .60)),
    ), child: Material(type: MaterialType.transparency, borderRadius: BorderRadius.circular(radius),
      child: Padding(padding: padding, child: child)));
  }
}
