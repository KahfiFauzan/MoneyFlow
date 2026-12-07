import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';

Future<void> openWalletDetail(BuildContext context, Wallet wallet, FinanceSummary summary,
    {VoidCallback? onStyle, String? accountName}) async {
  final preset = CardCatalog.resolve(wallet.type, wallet.name, wallet.cardPreset);
  final result = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (routeContext) => Scaffold(
    appBar: AppBar(title: Text(wallet.name)),
    body: PageBody(children: [
      Center(child: BankCardPreview(name: wallet.name, preset: preset,
        type: wallet.type, style: CardCatalog.resolveStyle(preset, wallet.cardPreset, wallet.cardStyle),
        compactFace: true, accountName: accountName)),
      const SizedBox(height: 16),
      Text('Saldo tercatat · ${wallet.type}', style: Theme.of(routeContext).textTheme.bodySmall),
      const SizedBox(height: 6),
      Text(idr(summary.walletBalance(wallet.name)), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600)),
      if (onStyle != null) Align(alignment: Alignment.centerLeft, child: ShadButton.outline(
        onPressed: () => Navigator.pop(routeContext, 'style'),
        leading: const Icon(Icons.style_outlined, size: 17), child: const Text('Ubah desain dompet'))),
      const SizedBox(height: 20), const Divider(),
      const SectionTitle('Riwayat dompet'),
      TransactionList(entries: summary.sorted.where((e) => e.wallet == wallet.name).toList(), groupByDate: true),
    ]),
  )));
  if (result == 'style' && context.mounted) onStyle?.call();
}
