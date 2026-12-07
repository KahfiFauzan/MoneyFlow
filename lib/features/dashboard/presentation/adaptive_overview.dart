import 'package:material_ui/material_ui.dart';

/// Preserve the same sections on every screen; wide screens put related
/// groups next to one another rather than enlarging a phone-sized column.
class AdaptiveOverview extends StatelessWidget {
  const AdaptiveOverview({super.key, required this.header, required this.primary,
    required this.secondary, required this.footer});
  final Widget header, footer;
  final List<Widget> primary, secondary;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final wide = constraints.maxWidth >= 760;
    Widget group(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return ListView(padding: EdgeInsets.fromLTRB(wide ? 24 : 16,20,wide ? 24 : 16,36),
      children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          header, const SizedBox(height:20),
          if(wide) Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Expanded(flex:6,child:group(primary)),const SizedBox(width:24),
            Expanded(flex:5,child:group(secondary)),
          ]) else ...[...primary,const SizedBox(height:24),...secondary],
          const SizedBox(height:28),footer,
        ])))]);
  });
}
