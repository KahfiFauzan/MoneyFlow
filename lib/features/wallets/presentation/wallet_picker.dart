import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../domain/card_catalog.dart';
import '../domain/wallet.dart';
import 'card_finish.dart';

/// A list of the user's existing wallets, not a catalog of unconnected banks.
Future<String?> chooseWallet(BuildContext context, List<Wallet> wallets, String selectedId) =>
  showModalBottomSheet<String>(context: context, isScrollControlled: true,
    useSafeArea: true, showDragHandle: true, constraints: const BoxConstraints(maxWidth: 520),
    builder: (context) => _WalletPicker(wallets: wallets, selectedId: selectedId));

class _WalletPicker extends StatefulWidget {
  const _WalletPicker({required this.wallets, required this.selectedId});
  final List<Wallet> wallets;
  final String selectedId;
  @override
  State<_WalletPicker> createState() => _WalletPickerState();
}

class _WalletPickerState extends State<_WalletPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final filtered = widget.wallets.where((wallet) {
      final preset = CardCatalog.resolve(wallet.type, wallet.name, wallet.cardPreset);
      return '${wallet.name} ${wallet.type} ${preset.issuer} ${preset.label}'
        .toLowerCase().contains(query.trim().toLowerCase());
    }).toList();
    final media = MediaQuery.of(context);
    return Padding(padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(top: false, child: SizedBox(
        height: ((media.size.height - media.viewInsets.bottom) * .68).clamp(160.0, 540.0).toDouble(),
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Pilih dompet', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ShadInput(placeholder: const Text('Cari dompet atau provider'),
              onChanged: (value) => setState(() => query = value)),
            const SizedBox(height: 10),
            Expanded(child: filtered.isEmpty ? Center(child: Text('Dompet tidak ditemukan.',
              style: TextStyle(color: colors.mutedForeground))) : ListView.separated(
              itemCount: filtered.length, separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final wallet = filtered[i];
                final preset = CardCatalog.resolve(wallet.type, wallet.name, wallet.cardPreset);
                final finish = CardFinish.resolve(preset,
                  CardCatalog.resolveStyle(preset, wallet.cardPreset, wallet.cardStyle));
                return ListTile(key: ValueKey('pick-wallet-${wallet.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: FrostedSurface(radius: 8, padding: const EdgeInsets.all(5),
                    child: Container(width: 32, height: 20, decoration: BoxDecoration(
                      color: finish.base, borderRadius: BorderRadius.circular(4)))),
                  title: Text(wallet.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${preset.issuer} · ${wallet.type}', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Icon(wallet.id == widget.selectedId ? Icons.check_rounded : Icons.chevron_right,
                    color: colors.primary, size: 20),
                  onTap: () => Navigator.pop(context, wallet.id));
              },
            )),
          ]),
        ),
      )),
    );
  }
}
