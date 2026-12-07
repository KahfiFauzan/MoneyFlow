import 'package:material_ui/material_ui.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import 'wallet_editor.dart';
import 'wallet_detail.dart';
import 'wallet_showcase.dart';
import '../../finance/domain/finance_entry.dart';

Future<void> addWalletDialog(BuildContext context, FinanceRepository repository, {Wallet? existing, String? accountName}) =>
  openWalletEditor(context, existing: existing, accountName: accountName, onSave: (draft) async {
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
    this.onStyle, this.onEdit, this.onDelete, this.accountName, this.onRecurringFor, this.onAnalyticsFor,this.archived=const [],this.onArchive,this.onRestore,this.onDeletePermanently});
  final List<Wallet> wallets,archived;
  final Future<void> Function(Wallet)? onArchive,onRestore,onDeletePermanently;
  final FinanceSummary summary;
  final VoidCallback onAdd, onRecurring, onAnalytics;
  final ValueChanged<Wallet> onRecord;
  final ValueChanged<Wallet>? onTransfer, onStyle, onRecurringFor, onAnalyticsFor;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget cards;
  final String? accountName;

  @override
  Widget build(BuildContext context) => WalletShowcase(
    wallets: wallets,archived:archived,onArchive:onArchive,onRestore:onRestore,onDeletePermanently:onDeletePermanently, summary: summary, onAdd: onAdd, onRecord: onRecord,
    onTransfer: onTransfer, onRecurring: onRecurring, onAnalytics: onAnalytics,
    onRecurringFor: onRecurringFor, onAnalyticsFor: onAnalyticsFor,
    onStyle: onStyle, onEdit: onEdit, onDelete: onDelete, extra: cards, accountName: accountName,
    onDetail: (wallet) => openWalletDetail(context, wallet, summary,
      onStyle: onStyle != null ? () => onStyle!(wallet) : null, accountName: accountName),
  );
}
