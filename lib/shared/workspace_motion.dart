import 'package:material_ui/material_ui.dart';

Duration motionDuration(BuildContext context, int milliseconds) =>
  MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: milliseconds);

AnimationStyle sheetMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context)
  ? AnimationStyle.noAnimation
  : const AnimationStyle(duration: Duration(milliseconds: 360),
    reverseDuration: Duration(milliseconds: 260));

/// Visual feedback follows pointer down immediately, without adding a gesture
/// recognizer or shrinking the hit target. Keyboard/tap actions stay on child.
class PressMotion extends StatefulWidget {
  const PressMotion({super.key, required this.child, this.enabled=true, this.depth=.035});
  final Widget child;
  final bool enabled;
  final double depth;
  @override State<PressMotion> createState()=>_PressMotionState();
}
class _PressMotionState extends State<PressMotion> {
  final Set<int> _pointers={};
  bool get _pressed=>widget.enabled&&_pointers.isNotEmpty;
  void _down(PointerDownEvent event){
    if(!widget.enabled)return;
    setState(()=>_pointers.add(event.pointer));
  }
  void _release(PointerEvent event){
    if(_pointers.contains(event.pointer)){setState(()=>_pointers.remove(event.pointer));}
  }
  @override void didUpdateWidget(covariant PressMotion oldWidget){
    super.didUpdateWidget(oldWidget);
    if(!widget.enabled)_pointers.clear();
  }
  @override Widget build(BuildContext context){
    final reduced=MediaQuery.disableAnimationsOf(context);
    return Listener(behavior:HitTestBehavior.translucent,onPointerDown:_down,
      onPointerUp:_release,onPointerCancel:_release,
      child:TweenAnimationBuilder<double>(
        tween:Tween<double>(end:!reduced&&_pressed?1-widget.depth:1),
        duration:motionDuration(context,_pressed?100:180),curve:Curves.easeOutCubic,
        child:widget.child,builder:(context,value,child)=>Transform.scale(
          key:const ValueKey('press-motion-transform'),scale:value,transformHitTests:false,child:child)));
  }
}

/// One finite transition for the incoming page. IndexedStack retains forms,
/// scroll offsets and chat state; inactive children never run their tickers.
class MotionPageStack extends StatefulWidget {
  const MotionPageStack({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override State<MotionPageStack> createState() => _MotionPageStackState();
}
class _MotionPageStackState extends State<MotionPageStack> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 300), value: 1);
  double _direction=1;
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(MediaQuery.disableAnimationsOf(context)){_motion.value=1;}
  }
  @override void didUpdateWidget(covariant MotionPageStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _direction=widget.index>oldWidget.index?1:-1;
      if (MediaQuery.disableAnimationsOf(context)) {
        _motion.value = 1;
      } else {
        _motion.forward(from: 0);
      }
    }
  }
  @override void dispose() { _motion.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final pages = IndexedStack(index: widget.index, children: [
      for (var i = 0; i < widget.children.length; i++)
        TickerMode(enabled: widget.index == i, child: widget.children[i]),
    ]);
    if (MediaQuery.disableAnimationsOf(context)) { return pages; }
    return ClipRect(child: AnimatedBuilder(animation: _motion, child: pages,
      builder: (context, child) {
        final t = Curves.easeOutQuart.transform(_motion.value);
        return Opacity(opacity: .68 + .32 * t,
          child: Transform.translate(offset: Offset(14 * _direction * (1-t),4*(1-t)),
            transformHitTests:false,child: child));
      },
    ));
  }
}

/// Entrance for new account or step content. The outgoing financial values
/// are removed immediately, including when the privacy switch is enabled.
class EntranceMotion extends StatelessWidget {
  const EntranceMotion({super.key, required this.child});
  final Widget child;
  @override Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: motionDuration(context, 300), curve: Curves.easeOutQuart,
    child: child,
    builder: (context, value, child) => Opacity(opacity: .62 + .38 * value,
      child: Transform.translate(offset: Offset(0,8*(1-value)),transformHitTests:false,
        child:Transform.scale(scale:.985+.015*value,transformHitTests:false,child:child))),
  );
}

/// Desktop and web route transitions. Native Android and Apple route builders
/// are retained to avoid overriding their system back gestures.
class WorkspaceRouteMotion extends PageTransitionsBuilder {
  const WorkspaceRouteMotion();
  @override Duration get transitionDuration=>const Duration(milliseconds:320);
  @override Duration get reverseTransitionDuration=>const Duration(milliseconds:240);
  @override Widget buildTransitions<T>(PageRoute<T> route,BuildContext context,
      Animation<double> animation,Animation<double> secondaryAnimation,Widget child){
    if(MediaQuery.disableAnimationsOf(context))return child;
    final eased=animation.drive(CurveTween(curve:Curves.easeOutCubic));
    return FadeTransition(opacity:eased,child:SlideTransition(
      position:eased.drive(Tween(begin:const Offset(0,.025),end:Offset.zero)),child:child));
  }
}

/// Shared modal route for tasks, with deliberate entrance and exit on every
/// platform. The underlying workspace and scroll state are not reconstructed.
/// Explicit dismiss/back retains the form's PopScope and save guards.
Future<T?> pushFeature<T>(BuildContext context,WidgetBuilder builder){
  final enter=motionDuration(context,380),exit=motionDuration(context,270);
  return Navigator.of(context).push<T>(PageRouteBuilder<T>(
    fullscreenDialog:true,transitionDuration:enter,reverseTransitionDuration:exit,
    pageBuilder:(context,animation,secondaryAnimation)=>builder(context),
    transitionsBuilder:(context,animation,secondaryAnimation,child){
      if(MediaQuery.disableAnimationsOf(context))return child;
      final eased=animation.drive(CurveTween(curve:Curves.easeOutCubic));
      return FadeTransition(
        key:const ValueKey('feature-route-fade'),
        opacity:eased.drive(Tween<double>(begin:.20,end:1)),
        child:SlideTransition(
          key:const ValueKey('feature-route-slide'),
          position:eased.drive(Tween<Offset>(begin:const Offset(0,.085),end:Offset.zero)),
          child:ScaleTransition(scale:eased.drive(Tween<double>(begin:.97,end:1)),child:child)));
    },
  ));
}
