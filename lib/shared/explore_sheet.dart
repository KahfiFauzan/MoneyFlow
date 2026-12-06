import 'package:material_ui/material_ui.dart';

class ExploreAction {
  const ExploreAction(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

Future<void> openExploreSheet(BuildContext context, List<ExploreAction> actions) =>
  showModalBottomSheet<void>(context: context, showDragHandle: true,
    isScrollControlled: true, useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (sheet) => SafeArea(top: false, child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('Jelajah', style: Theme.of(sheet).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600, letterSpacing: -.8)),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth < 280 ? 1 : 2;
          final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
          final scheme = Theme.of(context).colorScheme;
          return Wrap(spacing: 10, runSpacing: 10, children: [
            for (final action in actions)
              SizedBox(width: width, child: Material(
                color: scheme.surfaceContainerHighest.withValues(alpha: .65),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () {
                  Navigator.pop(sheet);
                  action.onTap();
                }, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                  child: Row(children: [
                    Icon(action.icon, size: 21), const SizedBox(width: 10),
                    Expanded(child: Text(action.label, style: const TextStyle(fontWeight: FontWeight.w500))),
                  ]))),
              )),
          ]);
        }),
      ]),
    )));
