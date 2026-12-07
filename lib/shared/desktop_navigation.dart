import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'app_identity.dart';
import 'brand_lockup.dart';
import 'fintech_surface.dart';
import 'workspace_motion.dart';
import 'moneyflow_language.dart';
import 'flow_glyph.dart';

class DesktopNavigation extends StatelessWidget {
  const DesktopNavigation({super.key, required this.labels, required this.icons,
    required this.selected, required this.onSelect, this.compact = false});
  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final bool compact;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return SizedBox(width: compact ? 76 : 214, child: FrostedSurface(radius: 0, tintOpacity: .62, blurSigma: 18,
      child: ListView(padding: const EdgeInsets.fromLTRB(14, 22, 14, 20), children: [
        if (compact) const Padding(padding: EdgeInsets.only(bottom:24),child:Center(child:MoneyFlowMark(size:34)))
        else const Padding(padding: EdgeInsets.only(left: 4, bottom: 28), child: BrandLockup()),
        if (!compact) Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: Text(tr(context,'PENCATATAN','WORKSPACE'), style: TextStyle(fontSize: 10, letterSpacing: 1.2,
            fontWeight: FontWeight.w600, color: colors.mutedForeground))),
        for (var i = 0; i < labels.length; i++)
          Padding(padding: const EdgeInsets.only(bottom: 4),
            child: Tooltip(message:labels[i],child: Semantics(selected: selected == i, button: true,
              child: AnimatedContainer(duration:motionDuration(context,220),curve:Curves.easeOutCubic,
                decoration:BoxDecoration(color:selected==i?colors.accent:Colors.transparent,borderRadius:BorderRadius.circular(14)),
                child:Material(type:MaterialType.transparency,borderRadius:BorderRadius.circular(14),
                child: PressMotion(child: InkWell(borderRadius: BorderRadius.circular(14), onTap: () => onSelect(i),
                  child: Padding(padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10, vertical: 12),
                    child: Row(children: [
                      AnimatedContainer(duration: motionDuration(context, 180), curve: Curves.easeOutCubic,
                        width: 3, height: selected == i ? 24 : 12, decoration: BoxDecoration(
                        color: selected == i ? colors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(2))),
                      SizedBox(width: compact ? 5 : 9),
                      AnimatedScale(scale: selected == i ? 1.08 : 1.0, duration: motionDuration(context, 180),
                        child: FlowGlyph.fromMaterial(icons[i], size: 22, selected: selected == i,
                          color: selected == i ? colors.primary : colors.mutedForeground)),
                      if (!compact) ...[const SizedBox(width: 10),
                      Expanded(child: Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: selected == i ? colors.primary : colors.foreground,
                          fontWeight: selected == i ? FontWeight.w600 : FontWeight.w400))),],
                    ])),
                )),
              )),
            ))),
        const SizedBox(height: 24), const Divider(), const SizedBox(height: 12),
        if (!compact) const CreatorCredit(),
      ]),
    ));
  }
}
