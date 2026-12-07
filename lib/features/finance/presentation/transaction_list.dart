import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import '../../../shared/moneyflow_language.dart';
import '../domain/finance_entry.dart';
import '../domain/transaction_filters.dart';
import 'transaction_detail.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({super.key, required this.entries, this.onEdit, this.onDelete, this.groupByDate = false});
  final List<FinanceEntry> entries;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final bool groupByDate;
  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return EmptyState(tr(context,'Tidak ada transaksi pada pilihan ini.','No transactions match your filters.'));
    Widget row(FinanceEntry entry) => _TransactionRow(entry: entry, onTap: () =>
      openTransactionDetail(context, entry, onEdit: onEdit, onDelete: onDelete));
    if (!groupByDate) {
      return Column(children: [
        for (final entry in entries) ...[row(entry), const Divider(height: 1)],
      ]);
    }
    final groups = groupEntriesByDay(entries);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final group in groups.entries) ...[
        Padding(padding: const EdgeInsets.fromLTRB(0, 20, 0, 6),
          child: Row(children: [
            Expanded(child: Text(dateLabel(group.key,english:MoneyFlowLanguage.maybeOf(context)?.english??false), style: Theme.of(context).textTheme.labelLarge)),
            Text(tr(context,'${group.value.length} transaksi','${group.value.length} transactions'),
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ])),
        for (final entry in group.value) ...[row(entry), const Divider(height: 1)],
      ],
    ]);
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.entry, required this.onTap});
  final FinanceEntry entry;
  final VoidCallback onTap;
  IconData get icon {
    if (entry.isTransfer) return CupertinoIcons.arrow_right_arrow_left;
    if (entry.isIncome) return CupertinoIcons.arrow_down_left;
    return switch (entry.category) {
      'Makanan' => CupertinoIcons.bag,
      'Transportasi' => CupertinoIcons.car_detailed,
      'Belanja' => CupertinoIcons.bag,
      'Tagihan' => CupertinoIcons.doc_text,
      'Hiburan' => CupertinoIcons.film,
      'Kesehatan' => CupertinoIcons.heart,
      _ => CupertinoIcons.arrow_up_right,
    };
  }
  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final amountColor = entry.isTransfer ? scheme.foreground :
      entry.isIncome ? AppTheme.incomeColor(context) : scheme.foreground;
    return Semantics(button: true, child: InkWell(onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(
          color: scheme.muted, borderRadius: BorderRadius.circular(12)),
          child: Center(child: Icon(icon, size: 19, color: entry.isIncome&&!entry.isTransfer?AppTheme.incomeColor(context):scheme.mutedForeground))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
          const SizedBox(height: 3),
          Text('${entry.wallet} · ${categoryLabel(context,entry.category)}', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: scheme.mutedForeground)),
        ])),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
            child: Text('${entry.amount > 0 ? '+' : ''}${idr(entry.amount)}',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: amountColor,
                fontFeatures: const [ui.FontFeature.tabularFigures()]))),
          const SizedBox(height: 3),
          Text('${entry.date.day} ${monthLabel(entry.date,english:MoneyFlowLanguage.maybeOf(context)?.english??false)}',
            style: TextStyle(fontSize: 11, color: scheme.mutedForeground)),
        ])),
      ])),
    ));
  }
}
