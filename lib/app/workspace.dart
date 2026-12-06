import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../core/formatters.dart';
import '../shared/layout.dart';
import '../shared/brand_lockup.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/finance/data/finance_repository.dart';
import '../features/finance/domain/finance_entry.dart';
import '../features/finance/domain/finance_summary.dart';
import '../features/finance/presentation/transaction_editor.dart';
import '../features/finance/presentation/transactions_page.dart';
import 'mobile_navigation.dart';
import '../features/wallets/domain/wallet.dart';
import '../features/wallets/presentation/wallets_page.dart';
import '../features/cards/data/card_repository.dart';
import '../features/cards/presentation/cards_section.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/analytics/presentation/analytics_page.dart';
import '../features/assistant/presentation/assistant_page.dart';
import '../features/subscriptions/data/subscription_repository.dart';
import '../features/subscriptions/presentation/subscription_screen.dart';

class Workspace extends StatefulWidget {
  const Workspace({super.key, required this.user, required this.auth, required this.dark, required this.onThemeChanged});
  final User user;
  final AuthRepository auth;
  final bool dark;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<Workspace> createState() => _WorkspaceState();
}
class _WorkspaceState extends State<Workspace> {
  late final repository = FinanceRepository(widget.user.uid);
  late final cards = CardRepository(widget.user.uid);
  late final subscriptions = SubscriptionRepository(widget.user.uid);
  late final entries = repository.watchEntries();
  late final wallets = repository.watchWallets();
  late String budgetMonth = monthKey(DateTime.now());
  late Stream<int?> budgetStream = repository.watchBudget(DateTime.now());
  int selected = 0;
  static const labels = ['Ringkasan','Transaksi','Dompet','Analitik','Asisten'];
  static const icons = [Icons.home_outlined, Icons.receipt_long_outlined,
    Icons.account_balance_wallet_outlined, Icons.bar_chart_outlined, Icons.chat_bubble_outline];
  Future<void> addEntry(List<Wallet> values, {FinanceEntry? entry}) async {
    if (values.isEmpty && entry == null) {
      notify(context, 'Tambahkan dompet sebelum membuat transaksi.');
      await addWalletDialog(context, repository);
      return;
    }
    await openTransactionEditor(context, repository, values, entry: entry);
  }
  Future<void> deleteEntry(FinanceEntry entry) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(entry.isTransfer ? 'Hapus kedua sisi transfer?' : 'Hapus transaksi?'),
      content: Text(entry.title), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
      ]));
    if (ok != true || !mounted) return;
    try { await repository.deleteEntry(entry); }
    catch (_) { if (mounted) notify(context, 'Transaksi gagal dihapus.'); }
  }
  Future<void> editName() async {
    final controller = TextEditingController(text: widget.user.displayName ?? '');
    try {
      final name = await showDialog<String>(context: context, builder: (c) => AlertDialog(
        title: const Text('Ubah nama'), content: ShadInput(controller: controller),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          ShadButton(onPressed: () => Navigator.pop(c, controller.text.trim()), child: const Text('Simpan'))]));
      if (name == null || !mounted) return;
      if (name.length < 2 || name.length > 40) { notify(context, 'Nama harus 2–40 karakter.'); return; }
      await widget.auth.updateName(name);
    } catch (_) { if (mounted) notify(context, 'Nama gagal diperbarui.'); }
    finally { Future<void>.delayed(const Duration(milliseconds: 350), controller.dispose); }
  }
  Future<void> openSubscriptions(List<Wallet> values) => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => SubscriptionScreen(repository: subscriptions,
      wallets: values.map((wallet) => wallet.name).toList())));

  Widget pages() => StreamBuilder<List<Wallet>>(stream: wallets, builder: (context, walletSnapshot) {
    if (walletSnapshot.hasError) return const Center(child: Text('Dompet gagal dimuat. Periksa koneksi dan aturan Firestore.'));
    if (!walletSnapshot.hasData) return const Center(child: CircularProgressIndicator());
    final values = walletSnapshot.data!;
    return StreamBuilder<List<FinanceEntry>>(stream: entries, builder: (context, entrySnapshot) {
      if (entrySnapshot.hasError) return const Center(child: Text('Transaksi gagal dimuat. Periksa koneksi dan aturan Firestore.'));
      if (!entrySnapshot.hasData) return const Center(child: CircularProgressIndicator());
      final summary = FinanceSummary(entrySnapshot.data!);
      return IndexedStack(index: selected, children: [
        DashboardPage(summary: summary, wallets: values, repository: repository, onAdd: () => addEntry(values),
          onTransactions: () => setState(() => selected = 1),
          onAnalytics: () => setState(() => selected = 3),
          onWallets: () => setState(() => selected = 2),
          onSubscriptions: () => openSubscriptions(values),
          onTransfer: values.length < 2 ? null : () => openTransactionEditor(context, repository, values, transfer: true)),
        TransactionsPage(entries: summary.sorted, onAdd: () => addEntry(values), onEdit: (e) => addEntry(values, entry: e), onDelete: deleteEntry),
        WalletsPage(wallets: values, summary: summary, onAdd: () => addWalletDialog(context, repository),
          onTransfer: () => openTransactionEditor(context, repository, values, transfer: true),
          onStyle: (wallet) => addWalletDialog(context, repository, existing: wallet), cards: CardsSection(repository: cards)),
        AnalyticsPage(summary: summary),
        StreamBuilder<int?>(stream: budgetStream, builder: (context, snapshot) => AssistantPage(summary: summary, budget: snapshot.data)),
      ]);
    });
  });
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (budgetMonth != monthKey(now)) { budgetMonth = monthKey(now); budgetStream = repository.watchBudget(now); }
    final wide = MediaQuery.sizeOf(context).width >= 820;
    return Scaffold(
      appBar: AppBar(title: const BrandLockup(), actions: [
        IconButton(tooltip: widget.dark ? 'Mode terang' : 'Mode gelap', onPressed: () => widget.onThemeChanged(!widget.dark),
          icon: Icon(widget.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined)),
        PopupMenuButton<String>(tooltip: 'Akun', onSelected: (v) async {
          if (v == 'name') await editName();
          if (v == 'logout') { try { await widget.auth.signOut(); } catch (_) { if (mounted) notify(context, 'Gagal keluar.'); } }
        }, itemBuilder: (_) => [
          PopupMenuItem(enabled: false, child: Text(widget.user.email ?? 'Akun')),
          const PopupMenuItem(value: 'name', child: Text('Ubah nama')),
          const PopupMenuItem(value: 'logout', child: Text('Keluar')),
        ]),
      ]),
      body: Column(children: [
        const Divider(height: 1),
        Expanded(child: Row(children: [
          if (wide) ...[
            NavigationRail(extended: true, minExtendedWidth: 190, selectedIndex: selected,
              onDestinationSelected: (i) => setState(() => selected = i),
              destinations: List.generate(labels.length, (i) => NavigationRailDestination(icon: Icon(icons[i]), label: Text(labels[i])))),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: pages()),
        ])),
      ]),
      bottomNavigationBar: wide ? null : MobileNavigation(selected: selected,
        onSelect: (i) => setState(() => selected = i), labels: labels, icons: icons),
    );
  }
}
