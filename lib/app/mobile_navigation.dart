import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MobileNavigation extends StatelessWidget {
  const MobileNavigation({super.key, required this.selected, required this.onSelect,
    required this.labels, required this.icons});
  final int selected;
  final ValueChanged<int> onSelect;
  final List<String> labels;
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Material(
      color: colors.card,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Divider(height: 1),
        SafeArea(top: false, child: Row(children: [
          for (var index = 0; index < labels.length; index++)
            Expanded(child: Semantics(
              selected: selected == index, button: true, label: labels[index],
              child: InkWell(onTap: () => onSelect(index), child: Padding(
                padding: const EdgeInsets.fromLTRB(2, 11, 2, 9),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedContainer(duration: const Duration(milliseconds: 140),
                    width: 24, height: 2, color: selected == index ? colors.primary : Colors.transparent),
                  const SizedBox(height: 6),
                  Icon(icons[index], size: 23, color: selected == index ? colors.primary : colors.mutedForeground),
                  const SizedBox(height: 4),
                  Text(labels[index], maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, fontWeight: selected == index ? FontWeight.w600 : FontWeight.w400,
                      color: selected == index ? colors.primary : colors.mutedForeground)),
                ]),
              )),
            )),
        ])),
      ]),
    );
  }
}
