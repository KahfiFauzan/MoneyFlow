import 'package:material_ui/material_ui.dart';

Duration motionDuration(BuildContext context, int milliseconds) =>
  MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: milliseconds);

/// Switch only the active page's paint, not its state. Hidden pages do not
/// tick animations, and the previous page is never composited into the new one.
class MotionPageStack extends StatefulWidget {
  const MotionPageStack({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override State<MotionPageStack> createState() => _MotionPageStackState();
}
class _MotionPageStackState extends State<MotionPageStack> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 220), value: 1);
  @override
  void didUpdateWidget(covariant MotionPageStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _motion.value = 1;
      } else {
        _motion.forward(from: 0);
      }
    }
  }
  @override
  void dispose() { _motion.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final pages = IndexedStack(index: widget.index, children: [
      for (var i = 0; i < widget.children.length; i++)
        TickerMode(enabled: widget.index == i, child: widget.children[i]),
    ]);
    if (MediaQuery.disableAnimationsOf(context)) { return pages; }
    return ClipRect(child: AnimatedBuilder(animation: _motion, child: pages,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_motion.value);
        return Opacity(opacity: .78 + .22 * t,
          child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child));
      },
    ));
  }
}

/// A small finite entrance transition, keyed by the selected account.
/// Does not retain the old account or animate amounts when privacy is enabled.
class EntranceMotion extends StatelessWidget {
  const EntranceMotion({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: motionDuration(context, 260), curve: Curves.easeOutCubic,
    child: child,
    builder: (context, value, child) => Opacity(opacity: .80 + .20 * value,
      child: Transform.translate(offset: Offset(8 * (1 - value), 0), child: child)),
  );
}
