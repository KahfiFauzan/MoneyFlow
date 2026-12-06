import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/presentation/transaction_list.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.summary, required this.repository, required this.onAdd, required this.onTransactions});
  final FinanceSummary summary;
  final FinanceRepository repository;
  final VoidCallback onAdd, onTransactions;
  @override
  Widget build(BuildContext context) => PageBody(children: [
    SectionTitle('Ringkasan', action: ShadButton(onPressed: onAdd, child: const Text('Tambah transaksi'))),
    const SizedBox(height: 24),
    Text('Total saldo tercatat', style: TextStyle(color: ShadTheme.of(context).colorScheme.mutedForeground)),
    const SizedBox(height: 6),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
      child: Text(idr(summary.balance), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w600, letterSpacing: -1.4))),
    const SizedBox(height: 20), const Divider(),
    Text(monthLabel(summary.now) + ' ' + summary.now.year.toString(), style: Theme.of(context).textTheme.titleMedium),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: _Metric(label: 'Pemasukan', value: summary.monthIncome, color: AppTheme.incomeColor(context))),
      Expanded(child: _Metric(label: 'Pengeluaran', value: summary.monthExpense, color: AppTheme.expenseColor(context))),
    ]),
    const SizedBox(height: 12), const Divider(), const SizedBox(height: 16),
    _Budget(summary: summary, repository: repository),
    const SizedBox(height: 28),
    SectionTitle('Transaksi terbaru', action: ShadButton.ghost(onPressed: onTransactions, child: const Text('Lihat semua'))),
    TransactionList(entries: summary.sorted.take(5).toList()),
  ]);
}
class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label), const SizedBox(height: 6),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(idr(value), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: color))),
  ]);
}
class _Budget extends StatefulWidget {
  const _Budget({required this.summary, required this.repository});
  final FinanceSummary summary;
  final FinanceRepository repository;
  @override
  State<_Budget> createState() => _BudgetState();
}
class _BudgetState extends State<_Budget> {
  late Stream<int?> stream = widget.repository.watchBudget(widget.summary.now);
  @override
  void didUpdateWidget(covariant _Budget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (monthKey(oldWidget.summary.now) != monthKey(widget.summary.now)) stream = widget.repository.watchBudget(widget.summary.now);
  }
  @override
  Widget build(BuildContext context) => StreamBuilder<int?>(stream: stream, builder: (context, snapshot) {
    if (snapshot.hasError) return const Text('Anggaran tidak dapat dimuat.');
    if (snapshot.connectionState == ConnectionState.waiting) return const LinearProgressIndicator();
    final budget = snapshot.data;
    final spent = widget.summary.monthExpense;
    return Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle('Anggaran bulanan', action: ShadButton.ghost(onPressed: () async {
        await showDialog<void>(context: context, builder: (_) => _BudgetEditor(repository: widget.repository, month: widget.summary.now, current: budget));
      }, child: Text(budget == null ? 'Atur' : 'Ubah'))),
      if (budget == null) const Text('Tetapkan batas pengeluaran bulan ini.')
      else ...[
        Text(idr(spent) + ' / ' + idr(budget)), const SizedBox(height: 10),
        LinearProgressIndicator(value: (spent / budget).clamp(0, 1).toDouble(),
          color: spent > budget ? AppTheme.expenseColor(context) : ShadTheme.of(context).colorScheme.primary),
        const SizedBox(height: 8), Text(spent > budget ? 'Melebihi anggaran ' + idr(spent - budget) : 'Sisa anggaran ' + idr(budget - spent)),
      ]
    ]));
  });
}
class _BudgetEditor extends StatefulWidget {
  const _BudgetEditor({required this.repository, required this.month, this.current});
  final FinanceRepository repository;
  final DateTime month;
  final int? current;
  @override
  State<_BudgetEditor> createState() => _BudgetEditorState();
}
class _BudgetEditorState extends State<_BudgetEditor> {
  late final controller = TextEditingController(text: widget.current?.toString() ?? '');
  bool busy = false;
  String? error;
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  Future<void> save() async {
    final amount = parseRupiah(controller.text);
    if (amount == null) { setState(() => error = 'Nominal tidak valid.'); return; }
    setState(() { busy = true; error = null; });
    try {
      await widget.repository.setBudget(widget.month, amount);
      if (mounted) Navigator.pop(context);
    } catch (_) { if (mounted) setState(() { busy = false; error = 'Gagal menyimpan anggaran.'; }); }
  }
  @override
  Widget build(BuildContext context) => AlertDialog(title: const Text('Anggaran bulanan'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      ShadInput(controller: controller, keyboardType: TextInputType.number, placeholder: const Text('Nominal Rp')),
      const SizedBox(height: 8), const Text('Isi 0 untuk menghapus batas anggaran.'),
      if (error != null) Text(error!),
    ]), actions: [ShadButton.outline(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Batal')),
      ShadButton(onPressed: busy ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan'))]);
}
