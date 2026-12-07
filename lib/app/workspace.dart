import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../core/formatters.dart';
import '../shared/layout.dart';
import '../shared/brand_lockup.dart';
import '../shared/app_identity.dart';
import '../shared/desktop_navigation.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/finance/data/finance_repository.dart';
import '../features/finance/domain/finance_entry.dart';
import '../features/finance/domain/finance_summary.dart';
import '../features/finance/data/spending_notifications.dart';
import '../features/finance/presentation/spending_review_page.dart';
import '../features/finance/presentation/transaction_editor.dart';
import '../features/finance/presentation/transactions_page.dart';
import '../shared/mobile_dock.dart';
import '../shared/explore_sheet.dart';
import '../features/wallets/domain/wallet.dart';
import '../features/wallets/presentation/wallets_page.dart';
import '../features/cards/data/card_repository.dart';
import '../features/cards/presentation/cards_section.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/analytics/presentation/analytics_page.dart';
import '../features/assistant/presentation/assistant_page.dart';
import '../features/subscriptions/data/subscription_repository.dart';
import '../features/subscriptions/presentation/subscription_screen.dart';
import '../features/calendar/presentation/calendar_screen.dart';
import '../features/financing/data/financing_repository.dart';
import '../features/financing/domain/financing_plan.dart';
import '../features/financing/presentation/financing_page.dart';
import '../features/financing/data/financing_notifications.dart';
import '../shared/moneyflow_language.dart';
import '../shared/fintech_surface.dart';
import '../shared/workspace_motion.dart';
import '../shared/getting_started.dart';
import '../features/profile/data/profile_photo_store.dart';
import '../features/profile/presentation/profile_photo_page.dart';
import '../features/financing/presentation/financing_editor.dart';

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
  late final recurring = subscriptions.watch();
  late final financing = FinancingRepository(widget.user.uid);
  late final financingStream = financing.watch();
  late final reminders=FinancingNotifications(widget.user.uid);
  late final spending=SpendingNotifications(widget.user.uid);
  int? activeBudget;
  void openReview()=>openSpendingReview(context,recentEntries,budget:activeBudget,service:spending);
  late String budgetMonth = monthKey(DateTime.now());
  late Stream<int?> budgetStream = repository.watchBudget(DateTime.now());
  int selected = 0;
  int beforeAssistant = 0;
  void openAssistant(){if(selected!=4){setState((){beforeAssistant=selected;selected=4;});}}
  void closeAssistant()=>setState(()=>selected=beforeAssistant);
  ProfilePhoto? profilePhoto;
  late final photoStore=ProfilePhotoStore(widget.user.uid);
  late final Future<void> profileLoaded;
  Future<void> loadProfilePhoto() async {
    await ProfilePhotoStore.discardInterruptedSelection();
    try { final photo=await photoStore.load(); if(mounted) { setState(()=>profilePhoto=photo); } } catch (_) {}
  }
  Future<void> editProfilePhoto() async {
    await profileLoaded;
    if(!mounted) { return; }
    await openProfilePhoto(context,name:widget.user.displayName??'',email:widget.user.email,
      photo:profilePhoto,onSave:(photo) async {
        await photoStore.save(photo);
        if(mounted) { setState(()=>profilePhoto=photo); }
      });
  }
  bool animateColors = true;
  static const _motionPreference = 'moneyflow_ambient_colors';
  Future<void> loadColorMotion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) { setState(() => animateColors = prefs.getBool(_motionPreference) ?? true); }
    } catch (_) {}
  }
  Future<void> toggleColorMotion() async {
    setState(() => animateColors = !animateColors);
    final enabled = animateColors;
    try { final prefs = await SharedPreferences.getInstance(); await prefs.setBool(_motionPreference, enabled); } catch (_) {}
  }
  List<Wallet> guideWallets=const [];
  @override void initState(){super.initState();profileLoaded=loadProfilePhoto();loadColorMotion();WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)maybeShowMoneyFlowGuide(context,widget.user.uid,navigateGuide);});}
  void navigateGuide(GuideDestination destination){
    if(!mounted)return;
    switch(destination){
      case GuideDestination.home: setState(()=>selected=0);
      case GuideDestination.wallets: setState(()=>selected=2);
      case GuideDestination.record: addEntry(guideWallets);
      case GuideDestination.bills: setState(()=>selected=5);
      case GuideDestination.simulation: openFinancingEditor(context,onSave:financing.save,simulationOnly:true);
      case GuideDestination.calendar: openCalendar(guideWallets);
      case GuideDestination.assistant: openAssistant();
    }
  }
  void openGuide()=>showMoneyFlowGuide(context,navigateGuide);
  List<FinanceEntry> recentEntries = const [];
  List<String> get labels => MoneyFlowLanguage.maybeOf(context)?.english == true ? const ['Overview','Transactions','Wallets','Analytics','Assistant','Bills & installments'] : const ['Ringkasan','Transaksi','Dompet','Analitik','Asisten','Tagihan & cicilan'];
  static const icons = [Icons.home_outlined, Icons.receipt_long_outlined,
    Icons.account_balance_wallet_outlined, Icons.bar_chart_outlined, Icons.chat_bubble_outline, Icons.receipt_long_outlined];
  Future<void> addEntry(List<Wallet> values, {FinanceEntry? entry, String? initialWallet, DateTime? initialDate}) async {
    if (values.isEmpty && entry == null) {
      notify(context, 'Tambahkan dompet sebelum membuat transaksi.');
      await addWalletDialog(context, repository, accountName: widget.user.displayName);
      return;
    }
    await openTransactionEditor(context, repository, values, entry: entry, initialWallet: initialWallet, initialDate: initialDate, recent: recentEntries);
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

  Future<void> openCalendar(List<Wallet> values) => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => CalendarScreen(finance: repository, subscriptions: subscriptions,
      onRecord: (date) => addEntry(values, initialDate: date),
      onRecurring: () => openSubscriptions(values), financing:financing.watch(),
      onBills:(){Navigator.of(context).pop();setState(()=>selected=5);})));

  Widget pages() => StreamBuilder<List<Wallet>>(stream: wallets, builder: (context, walletSnapshot) {
    if (walletSnapshot.hasError) return const Center(child: Text('Dompet gagal dimuat. Periksa koneksi dan aturan Firestore.'));
    if (!walletSnapshot.hasData) return const Center(child: CircularProgressIndicator());
    final values = walletSnapshot.data!;
    guideWallets=values;
    return StreamBuilder<List<FinanceEntry>>(stream: entries, builder: (context, entrySnapshot) {
      if (entrySnapshot.hasError) return const Center(child: Text('Transaksi gagal dimuat. Periksa koneksi dan aturan Firestore.'));
      if (!entrySnapshot.hasData) return const Center(child: CircularProgressIndicator());
      recentEntries = entrySnapshot.data!;
      final summary = FinanceSummary(recentEntries);
      return StreamBuilder<int?>(stream:budgetStream,builder:(context,budgetSnapshot){
      activeBudget=budgetSnapshot.hasError?null:budgetSnapshot.data;
      return StreamBuilder<List<FinancingPlan>>(stream: financingStream, builder: (context, billSnapshot) {
      final bills = billSnapshot.hasError ? null : billSnapshot.data;
      final stack = MotionPageStack(index: selected, children: [
        DashboardPage(summary: summary, wallets: values, repository: repository, accountName: widget.user.displayName, profilePhoto:profilePhoto,onProfile:editProfilePhoto,onAdd: () => addEntry(values),
          onTransactions: () => setState(() => selected = 1),
          onAnalytics: () => setState(() => selected = 3),
          onWallets: () => setState(() => selected = 2),
          onSubscriptions: () => openSubscriptions(values),
          onBills: () => setState(() => selected = 5), financing: bills,
          onSimulation:()=>openFinancingEditor(context,onSave:financing.save,simulationOnly:true),
          onCalendar:()=>openCalendar(values),onGuide:openGuide,onAssistant:openAssistant,
          onTransfer: values.length < 2 ? null : () => openTransactionEditor(context, repository, values, transfer: true, recent: recentEntries)),
        TransactionsPage(entries: summary.sorted, onAdd: () => addEntry(values), onEdit: (e) => addEntry(values, entry: e), onDelete: deleteEntry),
        WalletsPage(wallets: values, summary: summary, accountName: widget.user.displayName, onAdd: () => addWalletDialog(context, repository, accountName: widget.user.displayName),
          onRecord: (wallet) => addEntry(values, initialWallet: wallet.name),
          onTransfer: values.length < 2 ? null : (wallet) => openTransactionEditor(context, repository, values, transfer: true, initialWallet: wallet.name, recent: recentEntries),
          onRecurring: () => openSubscriptions(values), onAnalytics: () => setState(() => selected = 3),
          onEdit: (entry) => addEntry(values, entry: entry), onDelete: deleteEntry,
          onStyle: (wallet) => addWalletDialog(context, repository, existing: wallet, accountName: widget.user.displayName), cards: CardsSection(repository: cards)),
        AnalyticsPage(summary: summary, financing:bills,onCalendar: () => openCalendar(values)),
        StreamBuilder(stream: recurring, builder: (context, subscriptionSnapshot) =>
            AssistantPage(summary: summary, accountName: widget.user.displayName, budget: activeBudget,
              wallets: values, subscriptions: subscriptionSnapshot.hasError ? null : subscriptionSnapshot.data, financing: bills)),
        if (billSnapshot.hasError) const Center(child: Padding(padding: EdgeInsets.all(24),
          child: Text('Tagihan tidak dapat dimuat. Periksa koneksi dan akses Firestore untuk koleksi financing.')))
        else if (bills == null) const Center(child: CircularProgressIndicator())
        else FinancingPage(plans: bills, onSave: financing.save, onPaid: financing.confirmPaid,
          onRemove: financing.remove, onRecurring: () => openSubscriptions(values),
          onAssistant: openAssistant,
          reminderSettings: ReminderSettings(service:reminders)),
      ]);
      Widget sync(Widget child)=>SpendingNotificationSync(service:spending,entries:recentEntries,budget:activeBudget,
        child:FinancingNotificationSync(service:reminders,plans:bills,child:child));
      if (MediaQuery.sizeOf(context).width >= 820) return sync(stack);
      return sync(Column(children: [
        Expanded(child: stack),
        if (MediaQuery.viewInsetsOf(context).bottom == 0) MobileDock(selected: selected,billsIndex:5,assistantIndex:4, onSelect: (value) => setState(() => selected = value),
          onAdd: () => addEntry(values),
          onExplore: () => openExploreSheet(context, [
            ExploreAction('Transaksi', Icons.receipt_long_outlined, () => setState(() => selected = 1)),
            ExploreAction('Simulasi cicilan',Icons.calculate_outlined,()=>openFinancingEditor(context,onSave:financing.save,simulationOnly:true)),
            ExploreAction('Laporan',Icons.pie_chart_outline,()=>setState(()=>selected=3)),
            ExploreAction(tr(context,'Evaluasi pengeluaran','Spending review'),Icons.insights_rounded,openReview),
            ExploreAction('Panduan pengguna',Icons.help_outline,openGuide,group:ExploreGroup.settings),
            ExploreAction('Bahasa / Language',Icons.language,()=>openLanguageMenu(context),group:ExploreGroup.settings),
            ExploreAction('Langganan', Icons.repeat_rounded, () => openSubscriptions(values)),
            ExploreAction('Kalender', Icons.calendar_month_outlined, () => openCalendar(values)),
            ExploreAction('NFC & kartu e-money', Icons.nfc, () => openEmoneyCards(context, cards)),
            ExploreAction('Ubah nama', Icons.person_outline, editName,group:ExploreGroup.settings),
            ExploreAction('Foto profil',Icons.person_outline,editProfilePhoto,group:ExploreGroup.settings),
            ExploreAction('Tentang MoneyFlow', Icons.info_outline, () => openAboutMoneyFlow(context),group:ExploreGroup.settings),
             ExploreAction(animateColors?tr(context,'Matikan animasi warna','Pause color motion'):tr(context,'Aktifkan animasi warna','Enable color motion'),Icons.motion_photos_on_outlined,toggleColorMotion,group:ExploreGroup.settings),
          ])),
      ]));
      });
      });
    });
  });
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (budgetMonth != monthKey(now)) { budgetMonth = monthKey(now); budgetStream = repository.watchBudget(now); }
    final wide = MediaQuery.sizeOf(context).width >= 820;
    return Scaffold(
      appBar: AppBar(
        title: wide ? Text(labels[selected], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))
          : selected == 4 ? const Text('MoneyFlow AI', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600))
          : selected == 2 ? const Text('Dompet', style: TextStyle(fontWeight: FontWeight.w600)) : const BrandLockup(),
        actions: [
        if (!wide && selected != 4)
           Tooltip(message:tr(context,'Buka MoneyFlow AI','Open MoneyFlow AI'),child:ShadButton.ghost(
             height:42,padding:const EdgeInsets.symmetric(horizontal:8),onPressed:openAssistant,
             leading:const Icon(Icons.chat_bubble_outline_rounded,size:19),
             child:MediaQuery.sizeOf(context).width<390?const SizedBox.shrink():const Text('AI'))),
         if (!wide && selected == 4)
           IconButton(tooltip:tr(context,'Kembali ke halaman sebelumnya','Return to previous page'),
             onPressed:closeAssistant,icon:const Icon(Icons.arrow_back_rounded)),
         IconButton(tooltip: widget.dark ? 'Mode terang' : 'Mode gelap', onPressed: () => widget.onThemeChanged(!widget.dark),
          icon: Icon(widget.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined)),
        if(wide) IconButton(tooltip:'Language',icon:CountryFlag(english:MoneyFlowLanguage.maybeOf(context)?.english??false),onPressed:()=>openLanguageMenu(context)),
        if(selected==2) IconButton(tooltip:'NFC',icon:const Icon(Icons.nfc),onPressed:()=>openEmoneyCards(context,cards)),
        PopupMenuButton<String>(tooltip: 'Akun',icon:ProfileAvatar(name:widget.user.displayName??'',photo:profilePhoto,size:30), onSelected: (v) async {
          if (v == 'name') await editName();
          if (v == 'photo') await editProfilePhoto();
          if (v == 'spending' && context.mounted) openReview();
          if (v == 'about' && context.mounted) await openAboutMoneyFlow(context);
          if(v=='language' && context.mounted) await openLanguageMenu(context);
          if(v=='guide' && context.mounted) openGuide();
          if(v=='ambient' && context.mounted) await toggleColorMotion();
          if (v == 'logout') { try { await spending.close(); await reminders.close(); await widget.auth.signOut(); } catch (_) { if (context.mounted) notify(context, 'Gagal keluar.'); } }
        }, itemBuilder: (_) => [
          PopupMenuItem(enabled: false, child: Text(accountFirstName(widget.user.displayName).isNotEmpty
            ? accountFirstName(widget.user.displayName) : 'Akun')),
          PopupMenuItem(value:'photo',child:Text(tr(context,'Ubah foto profil','Edit profile photo'))),
          const PopupMenuItem(value: 'name', child: Text('Ubah nama')),
          PopupMenuItem(value:'language',child:Row(children:[CountryFlag(english:MoneyFlowLanguage.maybeOf(context)?.english??false),const SizedBox(width:10),Text(tr(context,'Bahasa','Language'))])),
          PopupMenuItem(value:'guide',child:Text(tr(context,'Panduan pengguna','User guide'))),
          PopupMenuItem(value:'spending',child:Text(tr(context,'Notifikasi & evaluasi','Notifications & review'))),
          PopupMenuItem(value:'ambient', child: Row(children: [
            Icon(animateColors ? Icons.motion_photos_on_outlined : Icons.motion_photos_off_outlined, size: 18),
            const SizedBox(width: 10), Expanded(child: Text(animateColors
              ? tr(context,'Matikan animasi warna','Pause color motion')
              : tr(context,'Aktifkan animasi warna','Enable color motion'))),
          ])),
          const PopupMenuItem(value: 'about', child: Text('Tentang MoneyFlow')),
          const PopupMenuItem(value: 'logout', child: Text('Keluar')),
        ]),
      ]),
      body: GlassWorkspace(animateColors: animateColors, child: Column(children: [
        const Divider(height: 1),
        Expanded(child: Row(children: [
          if (wide) ...[
            DesktopNavigation(labels: labels, icons: icons, selected: selected, compact: MediaQuery.sizeOf(context).width < 1100,
              onSelect: (i) {if(i==4){openAssistant();}else{setState(()=>selected=i);}}),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: pages()),
        ])),
      ])),
    );
  }
}
