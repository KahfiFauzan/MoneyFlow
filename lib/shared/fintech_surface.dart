import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Restrained lighting for the wallet, overview and dock only.
/// No live animations or full-screen backdrop filters.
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
    this.navy = false, this.padding = EdgeInsets.zero});
  final Widget child;
  final double radius;
  final bool navy;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final highContrast = MediaQuery.of(context).highContrast;
    final tint = navy ? const Color(0xFF17283F) : colors.card;
    final border = navy ? const Color(0xFF3D506B) : colors.border;
    final surface = DecoratedBox(decoration: BoxDecoration(
      color: highContrast ? tint : tint.withValues(alpha: navy ? .80 : .92),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    ), child: Padding(padding: padding, child: child));
    return ClipRRect(borderRadius: BorderRadius.circular(radius),
      child: highContrast ? surface : BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: surface));
  }
}
