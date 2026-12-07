import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/fintech_surface.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';

/// Wide layout: wallet selection and activity are parallel, not a stretched
/// mobile sheet. The parent still owns the selected ID and privacy state.
class DesktopWalletView extends StatelessWidget {
  const DesktopWalletView({super.key, required this.wallets, required this.selected,
    required this.hidden, required this.total, required this.balanceFor,
    required this.onToggle, required this.onAdd, required this.onSelect,
    required this.onDetail, required this.activity, this.accountName});
  final List<Wallet> wallets;
  final Wallet? selected;
  final bool hidden;
  final double total;
  final double Function(String) balanceFor;
  final VoidCallback onToggle, onAdd;
  final ValueChanged<Wallet> onSelect, onDetail;
  final Widget activity;
  final String? accountName;

  Widget card(Wallet wallet, {bool full = false}) {
    final preset = CardCatalog.resolve(wallet.type, wallet.name, wallet.cardPreset);
    return BankCardPreview(name: wallet.name, type: wallet.type, preset: preset,
      style: CardCatalog.resolveStyle(preset, wallet.cardPreset, wallet.cardStyle),
      compactFace: true, accountName: full ? accountName : null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final active = selected;
    return ColoredBox(color: colors.background, child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1320),
      child: Padding(padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Dompet & rekening', style: TextStyle(fontSize: 28,
                fontWeight: FontWeight.w600, letterSpacing: -.8)),
              const SizedBox(height: 4),
              Text('${wallets.length} dompet tercatat', style: TextStyle(
                color: colors.mutedForeground, fontSize: 13)),
            ])),
            ShadButton(height: 42, onPressed: onAdd, leading: const Icon(Icons.add_rounded, size: 19),
              child: const Text('Tambah dompet')),
          ]),
          const SizedBox(height: 20),
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 5, child: ListView(padding: EdgeInsets.zero, children: [
              NavyAtmosphere(radius: 20, child: Padding(padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    const Expanded(child: Text('Total saldo tercatat',
                      style: TextStyle(color: Color(0xFFB3C4DC), fontSize: 12))),
                    IconButton(tooltip: hidden ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                      onPressed: onToggle, color: const Color(0xFFE1ECFC),
                      icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 19)),
                  ]),
                  FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                    child: Text(hidden ? '••••••••' : idr(total),
                      style: const TextStyle(color: Color(0xFFF4F7FB), fontSize: 32,
                        fontWeight: FontWeight.w600, letterSpacing: -.8))),
                  if (active != null) ...[
                    const SizedBox(height: 18),
                    Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 340),
                      child: InkWell(borderRadius: BorderRadius.circular(16),
                        onTap: hidden ? null : () => onDetail(active),
                        child: card(active, full: true)))),
                    const SizedBox(height: 16),
                    FrostedSurface(navy: true, radius: 12, padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(active.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFFB3C4DC), fontSize: 12)),
                          const SizedBox(height: 3),
                          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                            child: Text(hidden ? '••••••' : idr(balanceFor(active.name)),
                              style: const TextStyle(color: Color(0xFFF4F7FB), fontSize: 20,
                                fontWeight: FontWeight.w600))),
                        ])),
                        IconButton(tooltip: 'Detail dompet', color: const Color(0xFFE1ECFC),
                          onPressed: hidden ? null : () => onDetail(active),
                          icon: const Icon(Icons.arrow_outward_rounded, size: 20)),
                      ])),
                  ] else
                    const Padding(padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('Tambahkan dompet pertama.', style: TextStyle(color: Color(0xFFB3C4DC)))),
                ]))),
              const SizedBox(height: 22),
              Row(children: [
                const Expanded(child: Text('Daftar dompet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
                Text('${wallets.length}', style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
              ]),
              const SizedBox(height: 10),
              for (final wallet in wallets)
                Padding(padding: const EdgeInsets.only(bottom: 8),
                  child: Material(color: wallet.id == active?.id ? colors.accent : colors.card,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(key: ValueKey('desktop-wallet-${wallet.id}'),
                      selected: wallet.id == active?.id,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: wallet.id == active?.id ? colors.primary : colors.border)),
                      leading: SizedBox(width: 66, height: 42, child: card(wallet)),
                      title: Text(wallet.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text(wallet.type, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
                      trailing: Icon(wallet.id == active?.id ? Icons.check_rounded : Icons.chevron_right_rounded,
                        size: 20, color: colors.primary),
                      onTap: () => onSelect(wallet)),
                  )),
            ])),
            const SizedBox(width: 20),
            Expanded(flex: 6, child: DecoratedBox(decoration: BoxDecoration(
              color: colors.card, border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(20)),
              child: ClipRRect(borderRadius: BorderRadius.circular(20), child: activity))),
          ])),
        ]),
      ),
    )));
  }
}
