import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'app_identity.dart';
import 'brand_lockup.dart';

class DesktopNavigation extends StatelessWidget {
  const DesktopNavigation({super.key, required this.labels, required this.icons,
    required this.selected, required this.onSelect});
  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return SizedBox(width: 214, child: ColoredBox(color: colors.card,
      child: ListView(padding: const EdgeInsets.fromLTRB(14, 22, 14, 20), children: [
        const Padding(padding: EdgeInsets.only(left: 4, bottom: 28), child: BrandLockup()),
        Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: Text('PENCATATAN', style: TextStyle(fontSize: 10, letterSpacing: 1.2,
            fontWeight: FontWeight.w600, color: colors.mutedForeground))),
        for (var i = 0; i < labels.length; i++)
          Padding(padding: const EdgeInsets.only(bottom: 4),
            child: Semantics(selected: selected == i, button: true,
              child: Material(color: selected == i ? colors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(borderRadius: BorderRadius.circular(10), onTap: () => onSelect(i),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    child: Row(children: [
                      Container(width: 3, height: 21, decoration: BoxDecoration(
                        color: selected == i ? colors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 9),
                      Icon(icons[i], size: 20, color: selected == i ? colors.primary : colors.mutedForeground),
                      const SizedBox(width: 10),
                      Expanded(child: Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: selected == i ? colors.primary : colors.foreground,
                          fontWeight: selected == i ? FontWeight.w600 : FontWeight.w400))),
                    ])),
                ),
              ),
            )),
        const SizedBox(height: 24), const Divider(), const SizedBox(height: 12),
        const CreatorCredit(),
      ]),
    ));
  }
}
