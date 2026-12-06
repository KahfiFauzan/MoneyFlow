import 'dart:ui' as ui;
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
    this.navy = false, this.padding = EdgeInsets.zero, this.tintOpacity});
  final Widget child;
  final double radius;
  final bool navy;
  final EdgeInsetsGeometry padding;
  final double? tintOpacity;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final highContrast = MediaQuery.of(context).highContrast;
    final tint = navy ? const Color(0xFF17283F) : colors.card;
    final border = navy ? const Color(0xFF3D506B) : colors.border;
    final surface = DecoratedBox(decoration: BoxDecoration(
      color: highContrast ? tint : tint.withValues(alpha: tintOpacity ?? (navy ? .80 : .92)),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    ), child: Padding(padding: padding, child: child));
    return ClipRRect(borderRadius: BorderRadius.circular(radius),
      child: highContrast ? surface : BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: surface));
  }
}

 
/// A static, low-contrast workspace backdrop. The two broad gradients are
/// paint-only; no whole-screen filter, timer or repeating animation.
class GlassWorkspace extends StatelessWidget {
  const GlassWorkspace({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    if (MediaQuery.highContrastOf(context)) {
      return ColoredBox(color: colors.background, child: child);
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(fit: StackFit.passthrough, children: [
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          gradient: RadialGradient(
            center: const Alignment(-.85, -.8), radius: 1.1,
            colors: [dark ? const Color(0xFF202F50) : const Color(0xFFE1EAF8), colors.background],
          ),
        ),
      ))),
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(
        decoration: BoxDecoration(gradient: RadialGradient(
          center: const Alignment(.95, .25), radius: .85,
          colors: [dark ? const Color(0x223F447F) : const Color(0x267A8BC6),
            const Color(0x007A8BC6)],
        )),
      ))),
      child,
    ]);
  }
}

/// Frosted financial hero: one clipped filter, with a broad reflection which
/// settles once on mount. Foreground amounts never animate through fake values.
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
        if (!contrast) Positioned.fill(child: IgnorePointer(child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => CustomPaint(painter: _GlassReflection(value)),
          ),
        ))),
        FrostedSurface(navy: true, radius: radius, tintOpacity: .48, padding: padding,
          child: Material(type: MaterialType.transparency, child: child)),
      ],
    ));
  }
}

class _GlassReflection extends CustomPainter {
  const _GlassReflection(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) { return; }
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF344C79), Color(0xFF243858), Color(0xFF3D416D)],
      stops: [0, .55, 1],
    ).createShader(rect));
    final w = size.width, h = size.height;
    final shift = (1 - progress) * w * .18;
    final ribbon = Path()
      ..moveTo(w * .48 + shift, h * 1.14)
      ..cubicTo(w * .86 + shift, h * .70, w * .57 + shift, h * .37, w * 1.07 + shift, -h * .16)
      ..lineTo(w * 1.29 + shift, -h * .16)
      ..cubicTo(w * .81 + shift, h * .49, w * 1.02 + shift, h * .80, w * .69 + shift, h * 1.14)
      ..close();
    canvas.drawPath(ribbon, Paint()..shader = const LinearGradient(
      begin: Alignment.topRight, end: Alignment.bottomLeft,
      colors: [Color(0x887CA8E0), Color(0x447E8CCA), Color(0x1876A5D9)],
    ).createShader(rect));
  }
  @override
  bool shouldRepaint(covariant _GlassReflection oldDelegate) => oldDelegate.progress != progress;
}
