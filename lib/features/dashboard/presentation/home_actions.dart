import 'package:material_ui/material_ui.dart';

class HomeActions extends StatelessWidget {
  const HomeActions({super.key, required this.onAdd, required this.onWallets, required this.onSubscriptions, this.onTransfer});
  final VoidCallback onAdd, onWallets, onSubscriptions;
  final VoidCallback? onTransfer;

  @override
  Widget build(BuildContext context) => Row(children: [
    _Action('Catat', Icons.add_rounded, onAdd, primary: true),
    _Action('Transfer', Icons.swap_horiz_rounded, onTransfer),
    _Action('Dompet', Icons.account_balance_wallet_outlined, onWallets),
    _Action('Rutin', Icons.repeat_rounded, onSubscriptions),
  ]);
}
class _Action extends StatelessWidget {
  const _Action(this.label, this.icon, this.onTap, {this.primary = false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(child: Semantics(button: true, enabled: onTap != null, child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(18),
      child: Opacity(opacity: onTap == null ? .42 : 1, child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(
            color: primary ? const Color(0xFFBBD5FF) : scheme.surfaceContainerHighest.withValues(alpha: .65),
            shape: BoxShape.circle),
            child: Icon(icon, size: 23, color: primary ? const Color(0xFF17243A) : scheme.onSurface)),
          const SizedBox(height: 8),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ]),
      )),
    )));
  }
}
