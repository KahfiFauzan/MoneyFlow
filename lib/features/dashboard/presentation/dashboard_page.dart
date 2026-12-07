import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/data/finance_repository.dart';
import 'budget_progress.dart';
import 'finance_dashboard.dart';
import '../../profile/data/profile_photo_store.dart';
import '../../financing/domain/financing_plan.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../wallets/domain/wallet.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.summary, required this.repository,
    required this.wallets, required this.onAdd, required this.onTransactions, required this.onWallets, required this.onAnalytics, required this.onSubscriptions,
    this.onTransfer, this.accountName, this.onBills, this.financing,this.onSimulation,this.onCalendar,this.onGuide,this.onAssistant,this.profilePhoto,this.onProfile,this.onExplore,this.onNfc,this.onWalletDetail,this.subscriptions});
  final FinanceSummary summary;
  final FinanceRepository repository;
  final List<Wallet> wallets;
  final VoidCallback onAdd, onTransactions, onWallets, onAnalytics, onSubscriptions;
  final VoidCallback? onTransfer, onBills,onSimulation,onCalendar,onGuide,onAssistant;
  final List<FinancingPlan>? financing;
  final List<Subscription>? subscriptions;
  final String? accountName;
  final ProfilePhoto? profilePhoto;
  final VoidCallback? onProfile,onExplore,onNfc;
  final ValueChanged<Wallet>? onWalletDetail;
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage> {
  bool hidden = false;
  @override
  Widget build(BuildContext context) {
    return FinanceDashboard(summary:widget.summary,wallets:widget.wallets,plans:widget.financing,subscriptions:widget.subscriptions,
      accountName:widget.accountName,profilePhoto:widget.profilePhoto,onProfile:widget.onProfile,hidden:hidden,onToggle:()=>setState(()=>hidden=!hidden),
      budget:_Budget(summary:widget.summary,repository:widget.repository),onAdd:widget.onAdd,
      onTransfer:widget.onTransfer,onWallets:widget.onWallets,onTransactions:widget.onTransactions,
      onAnalytics:widget.onAnalytics,onSubscriptions:widget.onSubscriptions,onBills:widget.onBills,
      onSimulation:widget.onSimulation,onCalendar:widget.onCalendar,onGuide:widget.onGuide,onAssistant:widget.onAssistant,onExplore:widget.onExplore,onNfc:widget.onNfc,onWalletDetail:widget.onWalletDetail);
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
    return LayoutBuilder(builder:(context,bounds)=>BudgetProgress(spent: widget.summary.monthExpense, budget: budget, now:widget.summary.now,compact:bounds.maxWidth<430,
      onEdit: () => openBudgetEditor(context, current: budget,
        onSave: (amount) => widget.repository.setBudget(widget.summary.now, amount))));
  });
}
