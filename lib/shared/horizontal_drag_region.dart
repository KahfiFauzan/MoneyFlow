import 'dart:ui' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

/// Enable pointer dragging on horizontal carousels on desktop and Flutter web.
/// Keep the platform's existing behavior for all other scroll properties.
class HorizontalDragRegion extends StatelessWidget {
  const HorizontalDragRegion({super.key,required this.child});
  final Widget child;
  @override Widget build(BuildContext context){
    final behavior=ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior:behavior.copyWith(dragDevices:{...behavior.dragDevices,
        PointerDeviceKind.mouse,PointerDeviceKind.touch,PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,PointerDeviceKind.trackpad}),
      child:child,
    );
  }
}
