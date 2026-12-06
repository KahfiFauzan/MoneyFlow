import 'package:material_ui/material_ui.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import 'wallet_editor.dart';
import 'wallet_detail.dart';
import 'wallet_showcase.dart';
import '../../finance/domain/finance_entry.dart';

Future<void> addWalletDialog(BuildContext context, FinanceRepository repository, {Wallet? existing}) =>
  openWalletEditor(context, existing: existing, onSave: (draft) async {
    if (existing != null) {
      await repository.updateWalletCard(existing, draft.cardPreset!, draft.cardStyle!);
    } else {
      await repository.addWallet(draft.name, draft.type,
        cardPreset: draft.cardPreset, cardStyle: draft.cardStyle);
    }
  });

class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key, required this.wallets, required this.summary,
    required this.onAdd, required this.onRecord, required this.onTransfer,
    required this.onRecurring, required this.onAnalytics, required this.cards,
    this.onStyle, this.onEdit, this.onDelete});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onAdd, onRecurring, onAnalytics;
  final ValueChanged<Wallet> onRecord;
  final ValueChanged<Wallet>? onTransfer, onStyle;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget cards;

  @override
  Widget build(BuildContext context) => WalletShowcase(
    wallets: wallets, summary: summary, onAdd: onAdd, onRecord: onRecord,
    onTransfer: onTransfer, onRecurring: onRecurring, onAnalytics: onAnalytics,
    onStyle: onStyle, onEdit: onEdit, onDelete: onDelete, extra: cards,
    onDetail: (wallet) => openWalletDetail(context, wallet, summary,
      onStyle: wallet.type == 'Bank' && onStyle != null ? () => onStyle!(wallet) : null),
  );
}
