import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'fintech_surface.dart';

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final horizontal = constraints.maxWidth >= 720 ? 32.0 : 16.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 36),
      children: [Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)))],
    );
  });
}
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action});
  final String title;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w600, fontSize: 19, letterSpacing: -.3))),
    if (action != null) ...[const SizedBox(width: 8), action!],
  ]);
}
class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(message, style: TextStyle(color: ShadTheme.of(context).colorScheme.mutedForeground)));
}
class Surface extends StatelessWidget {
  const Surface({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => GlassPanel(padding: const EdgeInsets.all(16), child: child);
}
void notify(BuildContext context, String message) {
  ShadToaster.of(context).show(ShadToast(title: Text(message)));
}
