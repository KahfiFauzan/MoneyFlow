import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../domain/finance_entry.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({super.key, required this.entries, this.onEdit, this.onDelete});
  final List<FinanceEntry> entries;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const EmptyState('Belum ada transaksi.');
    return Column(children: [
      for (final entry in entries) ...[
        ListTile(contentPadding: EdgeInsets.zero,
          leading: Icon(entry.isTransfer ? Icons.swap_horiz : entry.isIncome ? Icons.arrow_downward : Icons.arrow_upward, size: 20),
          title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(entry.wallet + ' · ' + entry.category + '\n' + dateLabel(entry.date)),
          isThreeLine: true,
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(idr(entry.amount), style: TextStyle(fontWeight: FontWeight.w600,
              color: entry.isTransfer ? null : entry.isIncome ? AppTheme.incomeColor(context) : AppTheme.expenseColor(context))),
            if (onDelete != null) PopupMenuButton<String>(onSelected: (v) {
              if (v == 'edit') onEdit?.call(entry); else onDelete?.call(entry);
            }, itemBuilder: (_) => [
              if (!entry.isTransfer && onEdit != null) const PopupMenuItem(value: 'edit', child: Text('Ubah')),
              const PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ]),
          ])),
        const Divider(height: 1),
      ]
    ]);
  }
}
class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key, required this.entries, required this.onAdd, required this.onEdit, required this.onDelete});
  final List<FinanceEntry> entries;
  final VoidCallback onAdd;
  final ValueChanged<FinanceEntry> onEdit, onDelete;
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}
class _TransactionsPageState extends State<TransactionsPage> {
  String search = '', filter = 'Semua';
  @override
  Widget build(BuildContext context) {
    final rows = widget.entries.where((e) =>
      (e.title + ' ' + e.wallet + ' ' + e.category).toLowerCase().contains(search.toLowerCase()) &&
      (filter == 'Semua' || filter == 'Masuk' && e.isIncome || filter == 'Keluar' && e.isExpense || filter == 'Transfer' && e.isTransfer)).toList();
    return PageBody(children: [
      SectionTitle('Transaksi', action: ShadButton(onPressed: widget.onAdd, child: const Text('Tambah'))),
      const SizedBox(height: 16), ShadInput(placeholder: const Text('Cari transaksi'), onChanged: (s) => setState(() => search = s)),
      const SizedBox(height: 12),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: SegmentedButton<String>(
        segments: ['Semua','Masuk','Keluar','Transfer'].map((e) => ButtonSegment(value: e, label: Text(e))).toList(),
        selected: {filter}, onSelectionChanged: (s) => setState(() => filter = s.first))),
      const SizedBox(height: 16),
      TransactionList(entries: rows, onEdit: widget.onEdit, onDelete: widget.onDelete),
    ]);
  }
}
