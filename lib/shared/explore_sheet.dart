import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'app_identity.dart';
import 'flow_glyph.dart';

class ExploreAction {
  const ExploreAction(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

Future<void> openExploreSheet(BuildContext context, List<ExploreAction> actions) =>
  showModalBottomSheet<void>(context: context, showDragHandle: true,
    isScrollControlled: true, useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (sheet) {
      final colors = ShadTheme.of(sheet).colorScheme;
      return SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const Text('Jelajah', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600, letterSpacing: -.7)),
          const SizedBox(height: 6),
          Text('Fitur dan pengaturan MoneyFlow', style: TextStyle(fontSize: 13, color: colors.mutedForeground)),
          const SizedBox(height: 16),
          for (final action in actions) ...[
            ShadButton.ghost(width: double.infinity, height: 51,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              expands: true,
              onPressed: () { Navigator.pop(sheet); action.onTap(); },
              leading: Container(width: 34, height: 34, decoration: BoxDecoration(
                color: colors.muted, borderRadius: BorderRadius.circular(9)),
                child: FlowGlyph.fromMaterial(action.icon, size: 21, color: colors.foreground)),
              trailing: Icon(Icons.chevron_right_rounded, size: 19, color: colors.mutedForeground),
              child: Text(action.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14))),
            Divider(height: 1, color: colors.border),
          ],
          const SizedBox(height: 18),
          const CreatorCredit(),
        ]),
      ));
    });
