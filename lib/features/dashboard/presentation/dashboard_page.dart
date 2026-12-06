import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/presentation/transaction_list.dart';
import 'balance_overview.dart';
import 'balance_trend.dart';
import '../../wallets/domain/wallet.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.summary, required this.repository,
    required this.wallets, required this.onAdd, required this.onTransactions, required this.onWallets, required this.onAnalytics, required this.onSubscriptions,
    this.onTransfer});
  final FinanceSummary summary;
  final FinanceRepository repository;
  final List<Wallet> wallets;
  final VoidCallback onAdd, onTransactions, onWallets, onAnalytics, onSubscriptions;
  final VoidCallback? onTransfer;
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage> {
  bool hidden = false;
  @override
  Widget build(BuildContext context) {
    final summary = widget.summary, wallets = widget.wallets;
    final repository = widget.repository;
    final onAdd = widget.onAdd, onTransfer = widget.onTransfer, onWallets = widget.onWallets;
    final onAnalytics = widget.onAnalytics, onTransactions = widget.onTransactions;
    return PageBody(children: [
    const SectionTitle('Ringkasan'),
    const SizedBox(height: 20),
    BalanceOverview(summary: summary, hidden: hidden, onToggle: () => setState(() => hidden = !hidden)),
    const SizedBox(height: 18),
    Wrap(spacing: 8, runSpacing: 8, children: [
      ShadButton(onPressed: onAdd, child: const Row(mainAxisSize: MainAxisSize.min,
        children: [Icon(Icons.add, size: 17), SizedBox(width: 6), Text('Transaksi')])),
      ShadButton.outline(onPressed: onTransfer, child: const Row(mainAxisSize: MainAxisSize.min,
        children: [Icon(Icons.swap_horiz, size: 17), SizedBox(width: 6), Text('Transfer')])),
      ShadButton.ghost(onPressed: onWallets, child: const Text('Dompet')),
      ShadButton.outline(onPressed: widget.onSubscriptions, child: const Row(mainAxisSize: MainAxisSize.min,
        children: [Icon(Icons.event_repeat_outlined, size: 17), SizedBox(width: 6), Text('Langganan')])),
    ]),
    const SizedBox(height: 26),
    if (hidden) const EmptyState('Nominal ringkasan disembunyikan. Ketuk ikon mata untuk menampilkan kembali.')
    else ...[
    BalanceTrend(summary: summary, onAnalytics: onAnalytics),
    const SizedBox(height: 22), const Divider(height: 1), const SizedBox(height: 18),
    SectionTitle('Dompet saya', action: ShadButton.ghost(onPressed: onWallets, child: const Text('Lihat semua'))),
    if (wallets.isEmpty) const EmptyState('Tambahkan dompet untuk mencatat saldo.'),
    for (final w in wallets.take(3)) ...[
      ListTile(contentPadding: EdgeInsets.zero, leading: Icon(w.type == 'Bank' ? Icons.account_balance_outlined : Icons.account_balance_wallet_outlined, size: 21),
        title: Text(w.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(w.type), trailing: Text(idr(summary.walletBalance(w.name)), style: const TextStyle(fontWeight: FontWeight.w600)),
        onTap: onWallets),
      const Divider(height: 1),
    ],
    const SizedBox(height: 22),
    _Budget(summary: summary, repository: repository),
    const SizedBox(height: 28),
    SectionTitle('Transaksi terbaru', action: ShadButton.ghost(
      onPressed: onTransactions, child: const Text('Lihat semua'))),
    const SizedBox(height: 4),
    TransactionList(entries: summary.sorted.take(5).toList()),
    ],
  ]);
  }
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
