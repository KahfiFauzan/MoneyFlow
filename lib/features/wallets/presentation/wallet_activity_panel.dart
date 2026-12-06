import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/presentation/transaction_list.dart';

/// A real scrollable sheet, sharing the same scroll controller as its list.
class WalletActivityPanel extends StatelessWidget {
  const WalletActivityPanel({super.key, required this.controller,
    required this.title, required this.rows, required this.hidden,
    required this.actions, required this.onExpand, this.onDetail,
    this.onEdit, this.onDelete, this.extra});

  final ScrollController controller;
  final String title;
  final List<FinanceEntry> rows;
  final bool hidden;
  final List<Widget> actions;
  final VoidCallback onExpand;
  final VoidCallback? onDetail;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Material(
      color: colors.card,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Center(child: Semantics(
            label: 'Perluas atau perkecil panel aktivitas',
            button: true,
            child: GestureDetector(
              onTap: onExpand,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(height: 28, width: 80, child: Center(
                child: Container(width: 36, height: 4,
                  decoration: BoxDecoration(color: colors.border,
                    borderRadius: BorderRadius.circular(3))),
              )),
            ),
          )),
          if (actions.isNotEmpty) ...[
            Row(children: actions),
            const SizedBox(height: 22),
          ],
          Row(children: [
            Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -.45))),
            if (onDetail != null)
              ShadButton.ghost(height: 38, padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: onDetail, child: const Text('Lihat semua')),
          ]),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
            child: KeyedSubtree(key: ValueKey('$title-$hidden'),
              child: hidden
                ? const Padding(padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Nominal dan aktivitas disembunyikan.', textAlign: TextAlign.center))
                : rows.isEmpty
                  ? Padding(padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(children: [
                        Icon(Icons.receipt_long_outlined, size: 30, color: colors.mutedForeground),
                        const SizedBox(height: 10),
                        Text('Belum ada aktivitas di dompet ini.', textAlign: TextAlign.center,
                          style: TextStyle(color: colors.mutedForeground)),
                      ]))
                  : TransactionList(entries: rows.take(8).toList(), onEdit: onEdit, onDelete: onDelete)),
          ),
          if (!hidden && extra != null) ...[
            const SizedBox(height: 18), const Divider(), const SizedBox(height: 12), extra!,
          ],
        ],
      ),
    );
  }
}

class WalletQuickAction extends StatelessWidget {
  const WalletQuickAction(this.label, this.icon, this.onTap, {super.key, this.primary = false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Expanded(child: Column(children: [
      ShadButton.ghost(width: 48, height: 48, padding: EdgeInsets.zero,
        enabled: onTap != null, onPressed: onTap,
        backgroundColor: primary ? colors.primary : colors.muted,
        foregroundColor: primary ? colors.primaryForeground : colors.foreground,
        child: Icon(icon, size: 23)),
      const SizedBox(height: 7),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11, color: colors.mutedForeground, fontWeight: FontWeight.w500)),
    ]));
  }
}
