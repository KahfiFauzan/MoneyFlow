import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../../shared/app_identity.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/presentation/transaction_list.dart';
import 'balance_overview.dart';
import 'adaptive_overview.dart';
import 'balance_trend.dart';
import 'budget_progress.dart';
import 'home_actions.dart';
import '../../financing/domain/financing_plan.dart';
import 'planning_panel.dart';
import '../../wallets/domain/wallet.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.summary, required this.repository,
    required this.wallets, required this.onAdd, required this.onTransactions, required this.onWallets, required this.onAnalytics, required this.onSubscriptions,
    this.onTransfer, this.accountName, this.onBills, this.financing,this.onSimulation,this.onCalendar,this.onGuide});
  final FinanceSummary summary;
  final FinanceRepository repository;
  final List<Wallet> wallets;
  final VoidCallback onAdd, onTransactions, onWallets, onAnalytics, onSubscriptions;
  final VoidCallback? onTransfer, onBills,onSimulation,onCalendar,onGuide;
  final List<FinancingPlan>? financing;
  final String? accountName;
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
    return AdaptiveOverview(header: AccountGreeting(displayName: widget.accountName), primary: [
    BalanceOverview(summary: summary, hidden: hidden, onToggle: () => setState(() => hidden = !hidden)),
    const SizedBox(height: 18),
    HomeActions(onAdd: onAdd, onTransfer: onTransfer, onWallets: onWallets, onSubscriptions: widget.onSubscriptions,onBills:widget.onBills),
    if (widget.onBills != null) ...[
      const SizedBox(height: 12), PlanningPanel(plans:widget.financing,hidden:hidden,onBills:widget.onBills!,onSimulation:widget.onSimulation??widget.onBills!,onCalendar:widget.onCalendar,onGuide:widget.onGuide),
    ],
    ], secondary: [
    if (hidden) const EmptyState('Nominal ringkasan disembunyikan. Ketuk ikon mata untuk menampilkan kembali.')
    else ...[
    _Budget(summary: summary, repository: repository),
    const SizedBox(height: 20), const Divider(height: 1), const SizedBox(height: 18),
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
    SectionTitle('Transaksi terbaru', action: ShadButton.ghost(
      onPressed: onTransactions, child: const Text('Lihat semua'))),
    const SizedBox(height: 4),
    TransactionList(entries: summary.sorted.take(5).toList()),
    ],
  ], footer: const CreatorCredit());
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
    return BudgetProgress(spent: widget.summary.monthExpense, budget: budget,
      onEdit: () => openBudgetEditor(context, current: budget,
        onSave: (amount) => widget.repository.setBudget(widget.summary.now, amount)));
  });
}
