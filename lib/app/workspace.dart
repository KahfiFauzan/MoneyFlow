import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../features/finance/data/transaction_notifications.dart';
import '../features/finance/domain/quick_entry.dart';
import '../features/subscriptions/domain/subscription.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import '../features/wallets/presentation/wallet_detail.dart';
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
import '../features/financing/presentation/bill_schedule_page.dart';
import '../features/subscriptions/presentation/subscriptions_page.dart';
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
  late final wallets = repository.watchWallets(includeArchived:true);
  late final recurring = subscriptions.watch();
  late final homeSubscriptions = subscriptions.watch();
  late final obligationSubscriptions = subscriptions.watch();
  late final financing = FinancingRepository(widget.user.uid);
  late final financingStream = financing.watch();
  late final reminders=FinancingNotifications(widget.user.uid);
  late final spending=SpendingNotifications(widget.user.uid);
  late final transactionNotices=TransactionNotifications(widget.user.uid);
  bool get english=>MoneyFlowLanguage.maybeOf(context)?.english??false;
  void transactionRecorded(TransactionDraft draft){
    if(!mounted)return;
    unawaited(transactionNotices.record(draft.id!=null?RecordedNotice.edited:switch(draft.mode){
      EntryMode.income=>RecordedNotice.income,EntryMode.expense=>RecordedNotice.expense,EntryMode.transfer=>RecordedNotice.transfer,
    },english:english));
  }
  Future<void> subscriptionPaid(Subscription row)async{
    final en=english;
    await subscriptions.confirmPayment(row);
    if(mounted)unawaited(transactionNotices.record(RecordedNotice.subscription,english:en));
  }
  Future<void> installmentPaid(FinancingPlan row)async{
    final en=english;
    await financing.confirmPaid(row);
    if(mounted)unawaited(transactionNotices.record(RecordedNotice.installment,english:en));
  }
  int? activeBudget;
  void openReview()=>openSpendingReview(context,recentEntries,budget:activeBudget,service:spending,transactionNotices:transactionNotices);
  late String budgetMonth = monthKey(DateTime.now());
  late Stream<int?> budgetStream = repository.watchBudget(DateTime.now());
  int selected = 0;
  String? obligationWallet;
  void showObligations({int tab=1,String? wallet})=>setState((){obligationWallet=wallet;selected=tab==0?6:5;});
  void openInstallments()=>setState(()=>selected=7);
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
      photo:profilePhoto,onSaveName:(name)=>widget.auth.updateName(name,expectedUid:widget.user.uid),onSave:(photo) async {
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
      case GuideDestination.bills: showObligations();
      case GuideDestination.simulation: openFinancingEditor(context,onSave:financing.save,simulationOnly:true);
      case GuideDestination.calendar: openCalendar(guideWallets);
      case GuideDestination.assistant: openAssistant();
    }
  }
  void openGuide()=>showMoneyFlowGuide(context,navigateGuide);
  List<FinanceEntry> recentEntries = const [];
  List<String> get labels => MoneyFlowLanguage.maybeOf(context)?.english == true ? const ['Overview','Transactions','Wallets','Analytics','Assistant','Bills','Subscriptions','Installments'] : const ['Ringkasan','Transaksi','Dompet','Laporan','Asisten','Tagihan','Langganan','Cicilan'];
  static const icons = [Icons.home_outlined, Icons.receipt_long_outlined,
    Icons.account_balance_wallet_outlined, Icons.bar_chart_outlined, Icons.chat_bubble_outline, Icons.receipt_long_outlined,
    Icons.repeat_rounded,Icons.credit_card_outlined];
  Future<void> addEntry(List<Wallet> values, {FinanceEntry? entry, String? initialWallet, DateTime? initialDate}) async {
    if (values.isEmpty && entry == null) {
      notify(context, 'Tambahkan dompet sebelum membuat transaksi.');
      await addWalletDialog(context, repository, accountName: widget.user.displayName);
      return;
    }
    await openTransactionEditor(context, repository, values, entry: entry, initialWallet: initialWallet, initialDate: initialDate, recent: recentEntries,onRecorded:transactionRecorded,
      onSubscription:(wallet)=>showObligations(tab:0,wallet:wallet),
      onInstallment:()=>openFinancingEditor(context,onSave:financing.save));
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
  Future<void> openSubscriptions(List<Wallet> values, {String? initialWallet}) => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => SubscriptionScreen(repository: subscriptions,
      wallets: values.map((wallet) => wallet.name).toList(),initialWallet:initialWallet,onPaid:subscriptionPaid,ledger:repository.watchEntries(),
      balances:{for(final w in values)w.name:FinanceSummary(recentEntries).walletBalance(w.name)})));

  Future<void> openCalendar(List<Wallet> values) => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => CalendarScreen(finance: repository, subscriptions: subscriptions,
      onRecord: (date) => addEntry(values, initialDate: date),
      onRecurring: () => openSubscriptions(values), financing:financing.watch(),
      onBills:(){Navigator.of(context).pop();showObligations();})));

  void openExplore()=>openExploreSheet(context, [
            ExploreAction(tr(context,'Tagihan','Bills'),CupertinoIcons.doc_text,()=>showObligations()),
            ExploreAction(tr(context,'Cicilan','Installments'),CupertinoIcons.creditcard,openInstallments),
            ExploreAction(tr(context,'Transaksi','Transactions'),CupertinoIcons.list_bullet_below_rectangle, () => setState(() => selected = 1)),
            ExploreAction(tr(context,'Simulasi cicilan','Installment calculator'),CupertinoIcons.plus_slash_minus,()=>openFinancingEditor(context,onSave:financing.save,simulationOnly:true)),
            ExploreAction(tr(context,'Laporan','Reports'),CupertinoIcons.chart_pie,()=>setState(()=>selected=3)),
            ExploreAction(tr(context,'Evaluasi pengeluaran','Spending review'),CupertinoIcons.waveform_path_ecg,openReview),
            ExploreAction(tr(context,'Panduan pengguna','User guide'),CupertinoIcons.book,openGuide,group:ExploreGroup.settings),
            ExploreAction('Bahasa / Language',CupertinoIcons.globe,()=>openLanguageMenu(context),group:ExploreGroup.settings),
            ExploreAction(tr(context,'Langganan','Subscriptions'),CupertinoIcons.repeat, () => showObligations(tab:0)),
            ExploreAction(tr(context,'Kalender','Calendar'),CupertinoIcons.calendar, () => openCalendar(guideWallets)),
            ExploreAction(tr(context,'NFC & kartu e-money','NFC & e-money cards'),CupertinoIcons.dot_radiowaves_right, () => openEmoneyCards(context, cards)),
            ExploreAction(tr(context,'Profil','Profile'),CupertinoIcons.person_crop_circle,editProfilePhoto,group:ExploreGroup.settings),
            ExploreAction(tr(context,'Tentang MoneyFlow','About MoneyFlow'),CupertinoIcons.info_circle, () => openAboutMoneyFlow(context),group:ExploreGroup.settings),
             ExploreAction(animateColors?tr(context,'Matikan animasi warna','Pause color motion'):tr(context,'Aktifkan animasi warna','Enable color motion'),animateColors?CupertinoIcons.pause_circle:CupertinoIcons.play_circle,toggleColorMotion,group:ExploreGroup.settings),
  ]);

  Widget pages() => StreamBuilder<List<Wallet>>(stream: wallets, builder: (context, walletSnapshot) {
    if (walletSnapshot.hasError) return const Center(child: Text('Dompet gagal dimuat. Periksa koneksi dan aturan Firestore.'));
    if (!walletSnapshot.hasData) return const Center(child: CircularProgressIndicator());
    final allWallets=walletSnapshot.data!;
    final values=allWallets.where((w)=>!w.archived).toList();
    final archived=allWallets.where((w)=>w.archived).toList();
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
        StreamBuilder(stream:homeSubscriptions,builder:(context,subSnapshot)=>DashboardPage(summary: summary, wallets: values, repository: repository,subscriptions:subSnapshot.hasError?null:subSnapshot.data, accountName: widget.user.displayName, profilePhoto:profilePhoto,onProfile:editProfilePhoto,onAdd: () => addEntry(values),
          onTransactions: () => setState(() => selected = 1),
          onAnalytics: () => setState(() => selected = 3),
          onWallets: () => setState(() => selected = 2),
          onWalletDetail:(wallet)=>openWalletDetail(context,wallet,summary,accountName:widget.user.displayName,
            onStyle:()=>addWalletDialog(context,repository,existing:wallet,accountName:widget.user.displayName)),
          onSubscriptions: () => showObligations(tab:0),
          onBills: () => showObligations(), financing: bills,
          onSimulation:()=>openFinancingEditor(context,onSave:financing.save,simulationOnly:true),
          onCalendar:()=>openCalendar(values),onGuide:openGuide,onAssistant:openAssistant,onExplore:openExplore,
          onNfc:()=>openEmoneyCards(context,cards),
          onTransfer: values.length < 2 ? null : () => openTransactionEditor(context, repository, values, transfer: true, recent: recentEntries,onRecorded:transactionRecorded))),
        TransactionsPage(entries:summary.sorted,walletNames:values.map((w)=>w.name).toList(),onAdd: () => addEntry(values), onEdit: (e) => addEntry(values, entry: e), onDelete: deleteEntry),
        WalletsPage(wallets: values,archived:archived,onArchive:repository.archiveWallet,onRestore:repository.restoreWallet,onDeletePermanently:repository.deleteArchivedWallet, summary: summary, accountName: widget.user.displayName, onAdd: () => addWalletDialog(context, repository, accountName: widget.user.displayName),
          onRecord: (wallet) => addEntry(values, initialWallet: wallet.name),
          onTransfer: values.length < 2 ? null : (wallet) => openTransactionEditor(context, repository, values, transfer: true, initialWallet: wallet.name, recent: recentEntries,onRecorded:transactionRecorded),
          onRecurring: () => showObligations(tab:0), onAnalytics: () => setState(() => selected = 3),
          onRecurringFor:(wallet)=>showObligations(tab:0,wallet:wallet.name),
          onAnalyticsFor:(wallet)=>Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>Scaffold(
            appBar:AppBar(title:Text(wallet.name)),body:SafeArea(top:false,child:AnalyticsPage(
              summary:summary,initialWallet:wallet.name,wallets:values.map((w)=>w.name).toList()))))),
          onEdit: (entry) => addEntry(values, entry: entry), onDelete: deleteEntry,
          onStyle: (wallet) => addWalletDialog(context, repository, existing: wallet, accountName: widget.user.displayName), cards: CardsSection(repository: cards)),
        AnalyticsPage(summary: summary, financing:bills,wallets:values.map((w)=>w.name).toList(),onCalendar: () => openCalendar(values)),
        StreamBuilder(stream: recurring, builder: (context, subscriptionSnapshot) =>
            AssistantPage(summary: summary, accountName: widget.user.displayName, budget: activeBudget,
              wallets: values, subscriptions: subscriptionSnapshot.hasError ? null : subscriptionSnapshot.data, financing: bills)),
        StreamBuilder(stream:homeSubscriptions,builder:(context,snapshot)=>BillSchedulePage(
          subscriptions:snapshot.hasError?null:snapshot.data,plans:bills,now:summary.now,
          onSubscriptions:()=>showObligations(tab:0),onInstallments:openInstallments,onCalendar:()=>openCalendar(values))),
        StreamBuilder(stream:obligationSubscriptions,builder:(context,snapshot){
          if(snapshot.hasError)return const Center(child:Text('Langganan tidak dapat dimuat.'));
          if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
          return SubscriptionsPage(key:ValueKey('scope-$obligationWallet'),rows:snapshot.data!,
            wallets:values.map((w)=>w.name).toList(),initialWallet:obligationWallet,balances:{for(final w in values)w.name:summary.walletBalance(w.name)},
            onSave:subscriptions.save,onActive:subscriptions.setActive,onDelete:subscriptions.delete,
            onPaid:subscriptionPaid);
        }),
        if(billSnapshot.hasError) const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Cicilan tidak dapat dimuat. Periksa koneksi dan izin Firestore.')))
        else if(bills==null) const Center(child:CircularProgressIndicator())
        else FinancingPage(plans:bills,onSave:financing.save,onPaid:installmentPaid,
          onRemove:financing.remove,onAssistant:openAssistant,onRecurring:()=>showObligations(tab:0),
          reminderSettings:ReminderSettings(service:reminders),embedded:true),
      ]);
      Widget sync(Widget child)=>SpendingNotificationSync(service:spending,entries:recentEntries,budget:activeBudget,
        child:FinancingNotificationSync(service:reminders,plans:bills,child:child));
      if (MediaQuery.sizeOf(context).width >= 820) return sync(stack);
      final showDock=MediaQuery.viewInsetsOf(context).bottom==0;
      return sync(Column(children:[
        Expanded(child:stack),
        if(showDock)MobileDock(
          selected:selected,assistantIndex:4,onSelect:(value){if(value==4){openAssistant();}else{setState(()=>selected=value);}},
          onAdd:()=>addEntry(values),onExplore:openExplore),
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
        backgroundColor:Theme.of(context).scaffoldBackgroundColor,
        title: wide ? Text(labels[selected], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))
          : selected == 4 ? const Text('MoneyFlow AI', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600))
          : selected == 0 ? const BrandLockup() : Text(labels[selected],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600)),
        actions: [
         if (!wide && selected == 4)
           IconButton(tooltip:tr(context,'Kembali ke halaman sebelumnya','Return to previous page'),
             onPressed:closeAssistant,icon:const Icon(CupertinoIcons.chevron_left)),
         IconButton(tooltip: widget.dark ? 'Mode terang' : 'Mode gelap', onPressed: () => widget.onThemeChanged(!widget.dark),
          icon: Icon(widget.dark ? CupertinoIcons.sun_max : CupertinoIcons.moon)),
        const LanguageSwitch(),
        if(selected==2) IconButton(tooltip:'NFC',icon:const Icon(CupertinoIcons.dot_radiowaves_right),onPressed:()=>openEmoneyCards(context,cards)),
        PopupMenuButton<String>(tooltip: 'Akun',icon:selected==0?const Icon(CupertinoIcons.ellipsis):ProfileAvatar(name:widget.user.displayName??'',photo:profilePhoto,size:30), onSelected: (v) async {
          if (v == 'profile') await editProfilePhoto();
          if (v == 'explore' && context.mounted) openExplore();
          if (v == 'spending' && context.mounted) openReview();
          if (v == 'about' && context.mounted) await openAboutMoneyFlow(context);
          if(v=='language' && context.mounted) await openLanguageMenu(context);
          if(v=='guide' && context.mounted) openGuide();
          if(v=='ambient' && context.mounted) await toggleColorMotion();
          if (v == 'logout') { try { await spending.close(); await reminders.close(); await widget.auth.signOut(); } catch (_) { if (context.mounted) notify(context, 'Gagal keluar.'); } }
        }, itemBuilder: (_) => [
          PopupMenuItem(enabled: false, child: Text(accountFirstName(widget.user.displayName).isNotEmpty
            ? accountFirstName(widget.user.displayName) : 'Akun')),
          PopupMenuItem(value:'explore',child:Text(tr(context,'Jelajah semua fitur','Explore all features'))),
          PopupMenuItem(value:'profile',child:Text(tr(context,'Edit profil','Edit profile'))),
          PopupMenuItem(value:'language',child:Row(children:[CountryFlag(english:MoneyFlowLanguage.maybeOf(context)?.english??false),const SizedBox(width:10),Text(tr(context,'Bahasa','Language'))])),
          PopupMenuItem(value:'guide',child:Text(tr(context,'Panduan pengguna','User guide'))),
          PopupMenuItem(value:'spending',child:Text(tr(context,'Notifikasi & evaluasi','Notifications & review'))),
          PopupMenuItem(value:'ambient', child: Row(children: [
            Icon(animateColors ? CupertinoIcons.pause_circle : CupertinoIcons.play_circle, size: 18),
            const SizedBox(width: 10), Expanded(child: Text(animateColors
              ? tr(context,'Matikan animasi warna','Pause color motion')
              : tr(context,'Aktifkan animasi warna','Enable color motion'))),
          ])),
          PopupMenuItem(value: 'about', child: Text(tr(context,'Tentang MoneyFlow','About MoneyFlow'))),
          PopupMenuItem(value: 'logout', child: Text(tr(context,'Keluar','Sign out'))),
        ]),
      ]),
      body: GlassWorkspace(animateColors: animateColors, child: Column(children: [
        if(wide||selected!=0)const Divider(height: 1),
        Expanded(child: Row(children: [
          if (wide) ...[
            DesktopNavigation(labels: labels, icons: icons, selected: selected, compact: MediaQuery.sizeOf(context).width < 1100,
              onSelect: (i) {if(i==4){openAssistant();}else if(i==5){showObligations();}else{setState(()=>selected=i);}}),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: pages()),
        ])),
      ])),
    );
  }
}
