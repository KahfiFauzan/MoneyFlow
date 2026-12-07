import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'app_identity.dart';
import 'flow_glyph.dart';
import 'fintech_surface.dart';
import 'moneyflow_language.dart';

enum ExploreGroup { finance, settings }

class ExploreAction {
  const ExploreAction(this.label, this.icon, this.onTap,{this.group=ExploreGroup.finance});
  final ExploreGroup group;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

Future<void> openExploreSheet(BuildContext context, List<ExploreAction> actions) =>
  showModalBottomSheet<void>(context: context, backgroundColor: Colors.transparent, showDragHandle: false,
    isScrollControlled: true, useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (sheet) {
      final colors = ShadTheme.of(sheet).colorScheme;
      return FrostedSurface(radius: 26, tintOpacity: .76, blurSigma: 20, child: SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 34,height: 4,decoration: BoxDecoration(color: colors.mutedForeground.withValues(alpha:.45),borderRadius:BorderRadius.circular(4)))),
          const SizedBox(height: 15),
          Text(tr(sheet,'Jelajah','Explore'), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w600, letterSpacing: -.7)),
          const SizedBox(height: 6),
          Text(tr(sheet,'Fitur dan pengaturan MoneyFlow','MoneyFlow features and settings'), style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
          const SizedBox(height: 16),
          for(final group in ExploreGroup.values)
            if(actions.any((a)=>a.group==group)) ...[
              Padding(padding:const EdgeInsets.only(bottom:9,top:5),child:Text(
                group==ExploreGroup.finance?tr(sheet,'Keuangan','Finance'):tr(sheet,'Akun & pengaturan','Account & settings'),
                style:TextStyle(fontSize:14,fontWeight:FontWeight.w600,color:colors.foreground))),
          LayoutBuilder(builder: (context,bounds) {
            final columns = bounds.maxWidth >= 430 ? 3 : 2;
            final width = (bounds.maxWidth - 8 * (columns - 1)) / columns;
            return Wrap(spacing: 8, runSpacing: 8, children: [
              for (final action in actions.where((a)=>a.group==group)) SizedBox(width: width, child: GlassPanel(
                radius: 14, padding: EdgeInsets.zero, child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () { Navigator.pop(sheet); action.onTap(); },
                  child: Padding(padding: const EdgeInsets.all(12), child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                      FlowGlyph.fromMaterial(action.icon, size: 25, color: colors.primary),
                      const SizedBox(height: 10),
                      Text(action.label, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  )),
                ),
              )),
            ]);
          }),
          const SizedBox(height:16),
          ],
          const SizedBox(height:2),
          const CreatorCredit(),
        ]),
      )));
    });
