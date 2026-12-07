import 'package:material_ui/material_ui.dart';
import '../data/finance_repository.dart';
import '../domain/finance_entry.dart';
import '../domain/quick_entry.dart';
import '../../wallets/domain/wallet.dart';
import 'quick_entry_page.dart';

Future<void> openTransactionEditor(BuildContext context, FinanceRepository repository,
    List<Wallet> wallets, {FinanceEntry? entry, bool transfer = false,
    String? initialWallet, DateTime? initialDate, List<FinanceEntry> recent = const [],
    ValueChanged<String>? onSubscription, VoidCallback? onInstallment,ValueChanged<TransactionDraft>? onRecorded}) =>
  openQuickEntry(context, wallets: wallets.map((w) => w.name).toList(),walletCards:wallets,
    entry: entry, transfer: transfer, initialWallet: initialWallet, initialDate: initialDate,
    recent:recent,onSubscription:onSubscription,onInstallment:onInstallment,onSave: (draft) async {
      if (draft.mode == EntryMode.transfer) {
        await repository.transfer(from: draft.wallet, to: draft.target!,
          amount: draft.amount, date: draft.date);
      } else {
        await repository.saveEntry(id: draft.id, title: draft.title,
          amount: draft.signedAmount.toInt(), category: draft.category,
          wallet: draft.wallet, date: draft.date);
      }
      onRecorded?.call(draft);
    });
