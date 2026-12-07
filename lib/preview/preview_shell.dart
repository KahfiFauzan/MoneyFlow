import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import '../features/assistant/presentation/assistant_page.dart';
import '../shared/mobile_dock.dart';
import '../shared/explore_sheet.dart';
import '../shared/layout.dart';
import '../shared/app_identity.dart';
import '../shared/brand_lockup.dart';
import '../shared/desktop_navigation.dart';
import '../features/analytics/presentation/analytics_page.dart';
import '../features/calendar/presentation/finance_calendar.dart';
import '../features/dashboard/presentation/budget_progress.dart';
import '../features/dashboard/presentation/finance_dashboard.dart';
import '../features/finance/domain/finance_entry.dart';
import '../features/finance/domain/finance_summary.dart';
import '../features/finance/presentation/spending_review_page.dart';
import '../features/finance/domain/quick_entry.dart';
import '../features/finance/presentation/quick_entry_page.dart';
import '../features/finance/presentation/transactions_page.dart';
import '../features/subscriptions/domain/subscription.dart';
import '../features/subscriptions/presentation/subscriptions_page.dart';
import '../features/wallets/domain/wallet.dart';
import '../features/wallets/domain/wallet_removal.dart';
import '../features/wallets/domain/card_catalog.dart';
import '../features/wallets/presentation/wallet_showcase.dart';
import '../features/wallets/presentation/wallet_detail.dart';
import '../features/wallets/presentation/wallet_editor.dart';
import 'preview_auth.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/financing/domain/financing_plan.dart';
import '../features/financing/presentation/financing_page.dart';
import '../features/financing/presentation/bill_schedule_page.dart';
import '../shared/getting_started.dart';
import '../features/profile/data/profile_photo_store.dart';
import '../features/profile/presentation/profile_photo_page.dart';
import '../shared/moneyflow_language.dart';
import '../shared/fintech_surface.dart';
import '../shared/workspace_motion.dart';
import '../features/cards/presentation/nfc_intro.dart';
import '../features/financing/presentation/financing_editor.dart';

class PreviewShell extends StatefulWidget {
  const PreviewShell({super.key, required this.dark, required this.onTheme, this.initialPreset, this.initialPage = 2, this.desktopPreview = false,this.showGuideOnStart=false});
  final bool dark;
  final CardPreset? initialPreset;
  final int initialPage;
  final bool desktopPreview,showGuideOnStart;
  final VoidCallback onTheme;
  @override
  State<PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<PreviewShell> {
  late int page = widget.initialPage;
  int sequence = 0;
  ProfilePhoto? profilePhoto;
  String profileName=demoAccountName;
  Future<void> editProfilePhoto()=>openProfilePhoto(context,name:profileName,
    photo:profilePhoto,preview:true,onSaveName:(name)async{if(mounted){setState(()=>profileName=name);}},
    onSave:(photo)async{if(mounted){setState(()=>profilePhoto=photo);}});
  int demoSession = 0;
  bool animateColors = Uri.base.queryParameters['motion'] != 'off';
  late bool desktopLayout=widget.desktopPreview;
  int? demoBudget = 2500000;
  bool hidden = false;
  late List<Wallet> allWallets = sampleWallets();
  List<Wallet> get wallets=>allWallets.where((w)=>!w.archived).toList();
  List<Wallet> get archivedWallets=>allWallets.where((w)=>w.archived).toList();
  late List<FinanceEntry> entries = sampleEntries();
  late List<Subscription> subscriptions = sampleSubscriptions();
  late List<FinancingPlan> financing = sampleFinancing();

  @override
  void initState() {
    super.initState();
    final preset = widget.initialPreset;
    if(Uri.base.queryParameters['page']=='reviews'){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted){openSpendingReview(context,entries,budget:demoBudget);}});}
    final authMode=switch(Uri.base.queryParameters['page']){'login'=>AuthMode.signIn,'register'=>AuthMode.register,'reset'=>AuthMode.reset,_=>null};
    if(authMode!=null){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted){openPreviewAuth(context,mode:authMode);}});}
    if(Uri.base.queryParameters['page']=='explore'){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted){openExplore();}});}
    if(Uri.base.queryParameters['page']=='profile'){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted){editProfilePhoto();}});}
    if(widget.showGuideOnStart && preset==null){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)maybeShowMoneyFlowGuide(context,'preview',navigateGuide);});}
    if (preset != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          editWallet(null, preset);
        }
      });
    }
  }

  void navigateGuide(GuideDestination destination){
    if(!mounted)return;
    switch(destination){
      case GuideDestination.home: select(0);
      case GuideDestination.wallets: select(2);
      case GuideDestination.record: record();
      case GuideDestination.bills: select(7);
      case GuideDestination.simulation: openFinancingEditor(context,onSave:saveFinancing,simulationOnly:true);
      case GuideDestination.calendar: select(5);
      case GuideDestination.assistant: select(6);
    }
  }
  void openGuide()=>showMoneyFlowGuide(context,navigateGuide);
  void openExplore()=>openExploreSheet(context,[
            ExploreAction(tr(context,'Tagihan','Bills'),CupertinoIcons.doc_text,()=>select(7)),
            ExploreAction(tr(context,'Cicilan','Installments'),CupertinoIcons.creditcard,()=>select(9)),
            ExploreAction(tr(context,'Transaksi','Transactions'),CupertinoIcons.list_bullet_below_rectangle,()=>select(1)),
            ExploreAction(tr(context,'Simulasi cicilan','Installment calculator'),CupertinoIcons.plus_slash_minus,()=>openFinancingEditor(context,onSave:saveFinancing,simulationOnly:true)),
            ExploreAction(tr(context,'Laporan','Reports'),CupertinoIcons.chart_pie,()=>select(3)),
            ExploreAction(tr(context,'Evaluasi pengeluaran','Spending review'),CupertinoIcons.waveform_path_ecg,()=>openSpendingReview(context,entries,budget:demoBudget)),
            ExploreAction(tr(context,'Panduan pengguna','User guide'),CupertinoIcons.book,openGuide,group:ExploreGroup.settings),
            ExploreAction(tr(context,'Langganan','Subscriptions'),CupertinoIcons.repeat,()=>select(4)),
            ExploreAction(tr(context,'NFC & kartu e-money','NFC & e-money cards'),CupertinoIcons.dot_radiowaves_right,()=>select(8)),
            ExploreAction(tr(context,'Kalender','Calendar'),CupertinoIcons.calendar,()=>select(5)),
            ExploreAction(animateColors ? tr(context,'Matikan animasi warna','Pause color motion') : tr(context,'Aktifkan animasi warna','Enable color motion'),animateColors?CupertinoIcons.pause_circle:CupertinoIcons.play_circle,()=>setState(()=>animateColors=!animateColors),group:ExploreGroup.settings),
            ExploreAction(tr(context,'Bahasa','Language'),CupertinoIcons.globe,()=>openLanguageMenu(context),group:ExploreGroup.settings),
            if(MediaQuery.sizeOf(context).width>=820)
              ExploreAction(desktopLayout?tr(context,'Preview layout HP','Preview phone layout'):
                tr(context,'Preview layout desktop','Preview desktop layout'),
                desktopLayout?CupertinoIcons.device_phone_portrait:CupertinoIcons.device_desktop,
                ()=>setState(()=>desktopLayout=!desktopLayout),group:ExploreGroup.settings),
            ExploreAction('Preview login', CupertinoIcons.arrow_right_square, () => openPreviewAuth(context),group:ExploreGroup.settings),
            ExploreAction(tr(context,'Reset data contoh','Reset demo data'),CupertinoIcons.arrow_clockwise,()=>setState((){allWallets=sampleWallets();entries=sampleEntries();subscriptions=sampleSubscriptions();financing=sampleFinancing();demoBudget=2500000;demoSession++;}),group:ExploreGroup.settings),
            ExploreAction(tr(context,'Profil','Profile'),CupertinoIcons.person_crop_circle,editProfilePhoto,group:ExploreGroup.settings),
            ExploreAction(tr(context,'Tentang MoneyFlow','About MoneyFlow'),CupertinoIcons.info_circle, () => openAboutMoneyFlow(context),group:ExploreGroup.settings),
          ]);

  List<Wallet> sampleWallets() => [
    const Wallet(id:'bca',name:'BCA',type:'Bank',cardPreset:'bca-xpresi',cardStyle:'Indigo'),
    const Wallet(id:'mandiri',name:'Mandiri',type:'Bank',cardPreset:'mandiri-gold',cardStyle:'Gold'),
    const Wallet(id:'blu',name:'blu',type:'Bank',cardPreset:'blu',cardStyle:'Cyan'),
    const Wallet(id:'gopay',name:'GoPay',type:'E-wallet',cardPreset:'gopay',cardStyle:'Cyan'),
    const Wallet(id:'shopeepay',name:'ShopeePay',type:'E-wallet',cardPreset:'shopeepay',cardStyle:'Orange'),
    const Wallet(id:'bni',name:'BNI',type:'Bank',cardPreset:'bni',cardStyle:'Orange'),
    const Wallet(id:'bsi',name:'BSI',type:'Bank',cardPreset:'bsi',cardStyle:'Teal'),
    const Wallet(id:'tokopedia',name:'Tokopedia Card',type:'Bank',cardPreset:'bri-tokopedia',cardStyle:'Black'),
    const Wallet(id:'superbank',name:'Superbank',type:'Bank',cardPreset:'superbank',cardStyle:'Green'),
    const Wallet(id:'ovo',name:'OVO',type:'E-wallet',cardPreset:'ovo',cardStyle:'Purple'),
    const Wallet(id:'maybank',name:'Maybank',type:'Bank',cardPreset:'maybank',cardStyle:'Yellow'),
    const Wallet(id:'cash',name:'Tunai',type:'Tunai',cardPreset:'cash',cardStyle:'Emerald'),
  ];

  List<FinanceEntry> sampleEntries() {
    final now = DateTime.now();
    FinanceEntry row(String title, double amount, String wallet, String category, int days) =>
      FinanceEntry(id:'demo-${++sequence}',title:title,amount:amount,wallet:wallet,category:category,
        date:DateTime(now.year,now.month,now.day-days,12));
    return [
      row('Gaji',6500000,'BCA','Gaji',5),
      row('Makan siang',-28000,'BCA','Makanan',0),
      row('Transportasi',-45000,'BCA','Transportasi',1),
      row('Belanja bulanan',-320000,'BCA','Belanja',2),
      row('Saldo awal',2300000,'Mandiri','Lainnya',7),
      row('Internet',-350000,'Mandiri','Tagihan',2),
      row('Saldo awal',800000,'blu','Lainnya',4),
      row('Saldo awal',175000,'GoPay','Lainnya',3),
      row('Kopi',-25000,'GoPay','Makanan',0),
    ];
  }

  List<Subscription> sampleSubscriptions() {
    final now=DateTime.now();
    Subscription row(String name,String service,int amount,int days,String wallet) {
      final due=DateTime(now.year,now.month,now.day+days);
      return Subscription(id:'demo-${++sequence}',name:name,service:service,amount:amount,
        wallet:wallet,cycle:BillingCycle.monthly,due:due,anchorDay:due.day);
    }
    return [
      row('YouTube Premium','youtube',69000,1,'BCA'),
      row('Spotify','spotify',55000,4,'GoPay'),
      row('ChatGPT','chatgpt',320000,10,'Mandiri'),
      row('iCloud+','icloud',15000,15,'BCA'),
    ];
  }

  List<FinancingPlan> sampleFinancing() {
    final now = DateTime.now();
    FinancingPlan plan(String provider, String title, int price, int months, double rate, int days, {int paid=0,int dp=0,double? grams}) => FinancingPlan(
      id:'demo-${++sequence}',provider:provider,name:title,price:price,downPayment:dp,fee:0,months:months,
      rate:rate,period:InterestPeriod.monthly,method:InterestMethod.flat,
      firstDue:DateTime(now.year,now.month,now.day+days),paid:paid,grams:grams);
    return [plan('SPayLater','Belanja kebutuhan',1200000,3,2,3),
      plan('GoPayLater','Tagihan GoPayLater',350000,1,0,-2),
      plan('Cicil Emas Pegadaian','Emas 5 gram',6000000,12,1,9,dp:1200000,grams:5)];
  }

  Future<void> saveFinancing(FinancingPlan row) async {
    row.validate();
    setState(() {
      if (row.id.isEmpty) { financing.add(row.copyWith(id:'demo-${++sequence}')); }
      else {
        final i=financing.indexWhere((p)=>p.id==row.id && p.paid==0);
        if (i<0 || row.paid!=0) throw StateError('Rencana telah berubah.');
        financing[i]=row;
      }
    });
  }
  Future<void> paidFinancing(FinancingPlan row) async {
    final i=financing.indexWhere((p)=>p.id==row.id && p.paid==row.paid && !p.complete);
    if(i<0) throw StateError('Rencana telah berubah.');
    setState(()=>financing[i]=row.copyWith(paid:row.paid+1));
  }
  Future<void> removeFinancing(FinancingPlan row) async => setState(()=>financing.removeWhere((p)=>p.id==row.id));

  int beforeAssistant=0;
  String? subscriptionScope,reportScope;
  void select(int value)=>setState((){if(value==6&&page!=6){beforeAssistant=page;}if(value==3)reportScope=null;if(value==4)subscriptionScope=null;page=value;});

  Future<void> record({Wallet? wallet, DateTime? date, bool transfer = false, FinanceEntry? entry}) =>
    openQuickEntry(context, wallets: wallets.map((w) => w.name).toList(),walletCards:wallets,
      initialWallet: wallet?.name, initialDate: date, transfer: transfer,
      entry:entry,recent:entries,
      onSubscription:(name)=>setState((){subscriptionScope=name;page=4;}),
      onInstallment:()=>openFinancingEditor(context,onSave:saveFinancing),onSave: (draft) async {
        if (!mounted) return;
        setState(() {
          if (draft.mode == EntryMode.transfer) {
            final debit = 'demo-${++sequence}', credit = 'demo-${++sequence}';
            entries.addAll([
              FinanceEntry(id: debit, title: draft.title, amount: draft.signedAmount,
                category: 'Transfer', wallet: draft.wallet, date: draft.date,
                transferId: debit, peerId: credit),
              FinanceEntry(id: credit, title: 'Transfer dari ${draft.wallet}', amount: -draft.signedAmount,
                category: 'Transfer', wallet: draft.target!, date: draft.date,
                transferId: debit, peerId: debit),
            ]);
          } else {
            final row = FinanceEntry(id: draft.id ?? 'demo-${++sequence}', title: draft.title,
              amount: draft.signedAmount, category: draft.category, wallet: draft.wallet, date: draft.date);
            if (draft.id == null) {
              entries.add(row);
            } else {
              final index = entries.indexWhere((e) => e.id == draft.id);
              if (index >= 0) {
                entries[index] = row;
              }
            }
          }
        });
      });

  Future<void> editWallet([Wallet? existing, CardPreset? initialPreset]) => openWalletEditor(context,
    existing: existing, initialPreset: initialPreset, accountName: profileName, onSave: (draft) async {
      if (existing == null && allWallets.any((w) => w.name.toLowerCase() == draft.name.toLowerCase())) {
        throw StateError('Nama dompet sudah digunakan.');
      }
      if (!mounted) return;
      setState(() {
        if (existing == null) {
          allWallets.add(Wallet(id: 'demo-${++sequence}', name: draft.name,
            type: draft.type, cardPreset: draft.cardPreset, cardStyle: draft.cardStyle));
        } else {
          allWallets = allWallets.map((w) => w.id == draft.id ? draft : w).toList();
        }
      });
    });

  Future<void> archiveWallet(Wallet wallet)async{
    WalletRemovalCheck.fromEntries(wallet.name,entries,subscriptions.where((s)=>s.wallet==wallet.name).length).requireAllowed();
    if(mounted)setState(()=>allWallets=allWallets.map((w)=>w.id==wallet.id?w.withArchived(true):w).toList());
  }
  Future<void> restoreWallet(Wallet wallet)async{
    if(mounted)setState(()=>allWallets=allWallets.map((w)=>w.id==wallet.id?w.withArchived(false):w).toList());
  }

  Future<void> deleteArchivedWallet(Wallet wallet)async{
    if(!archivedWallets.any((w)=>w.id==wallet.id))throw StateError('Dompet belum diarsipkan.');
    WalletRemovalCheck.fromEntries(wallet.name,entries,subscriptions.where((s)=>s.wallet==wallet.name).length).requirePermanentDeletion();
    if(mounted)setState(()=>allWallets.removeWhere((w)=>w.id==wallet.id));
  }

  Future<void> saveSubscription(Subscription row) async {
    row.validate();
    setState(() {
      if (row.id.isEmpty) {
        subscriptions.add(row.copyWith(id: 'demo-${++sequence}'));
      } else {
        final i = subscriptions.indexWhere((s) => s.id == row.id);
        if (i >= 0) {
          subscriptions[i] = row;
        }
      }
    });
  }

  Future<void> setActive(Subscription row,bool active) async => setState(() {
    subscriptions = subscriptions.map((s)=>s.id==row.id?s.copyWith(active:active):s).toList();
  });

  Future<void> deleteSubscription(Subscription row) async =>
    setState(()=>subscriptions.removeWhere((s)=>s.id==row.id));

  Future<void> pay(Subscription row) async {
    final i=subscriptions.indexWhere((s)=>s.id==row.id);
    if (i < 0 || !subscriptions[i].active || subscriptions[i].due != row.due) {
      throw StateError('Jadwal berubah.');
    }
    setState(() {
      entries.add(FinanceEntry(id:'demo-${++sequence}',title:row.name,amount:-row.amount.toDouble(),
        category:'Tagihan',wallet:row.wallet,date:DateTime.now()));
      subscriptions[i]=row.copyWith(due:nextBillingDate(row.due,row.cycle,row.anchorDay),lastPaidAt:DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary=FinanceSummary(entries);
    final wide = desktopLayout && MediaQuery.sizeOf(context).width >= 820;
    final titles=MoneyFlowLanguage.maybeOf(context)?.english==true?['Overview','Transactions','Wallets','Reports','Subscriptions','Calendar','MoneyFlow AI','Bills','NFC cards','Installments']:['Ringkasan','Transaksi','Dompet','Laporan','Langganan','Kalender','MoneyFlow AI','Tagihan','Kartu NFC','Cicilan'];
    const navPages=[0,1,2,3,7,4,9,5,6,8];
    final views=[
      FinanceDashboard(summary:summary,wallets:wallets,plans:financing,subscriptions:subscriptions,accountName:profileName,profilePhoto:profilePhoto,onProfile:editProfilePhoto,
        hidden:hidden,onToggle:()=>setState(()=>hidden=!hidden),
        budget:LayoutBuilder(builder:(context,bounds)=>BudgetProgress(compact:bounds.maxWidth<430,spent:summary.monthExpense,budget:demoBudget,now:summary.now,
          onEdit:()=>openBudgetEditor(context,current:demoBudget,onSave:(amount) async {
            if(mounted){setState(()=>demoBudget=amount==0?null:amount);}
          }))),
        onAdd:()=>record(),onTransfer:()=>record(transfer:true),onWallets:()=>select(2),
        onWalletDetail:(wallet)=>openWalletDetail(context,wallet,summary,accountName:profileName,onStyle:()=>editWallet(wallet)),
        onTransactions:()=>select(1),onAnalytics:()=>select(3),onSubscriptions:()=>select(4),
        onBills:()=>select(7),onSimulation:()=>openFinancingEditor(context,onSave:saveFinancing,simulationOnly:true),
        onCalendar:()=>select(5),onAssistant:()=>select(6),onGuide:openGuide,onExplore:openExplore,onNfc:()=>select(8),onEdit:(entry)=>record(entry:entry)),
      TransactionsPage(entries:summary.sorted,walletNames:wallets.map((w)=>w.name).toList(),onAdd:()=>record(),onEdit:(entry)=>record(entry:entry),onDelete:(entry)async{
        final confirmed=await showDialog<bool>(context:context,builder:(dialog)=>AlertDialog(
          title:Text(entry.isTransfer?'Hapus kedua sisi transfer?':'Hapus transaksi?'),content:Text(entry.title),
          actions:[TextButton(onPressed:()=>Navigator.pop(dialog,false),child:const Text('Batal')),
            TextButton(onPressed:()=>Navigator.pop(dialog,true),child:const Text('Hapus'))]));
        if(mounted&&confirmed==true)setState(()=>entries.removeWhere((e)=>e.id==entry.id||(entry.isTransfer&&e.transferId==entry.transferId)));
      }),
      WalletShowcase(wallets:wallets,archived:archivedWallets,onArchive:archiveWallet,onRestore:restoreWallet,onDeletePermanently:deleteArchivedWallet,summary:summary,accountName:profileName,
        showPickerOnStart:Uri.base.queryParameters['page']=='wallet-picker',onAdd:()=>editWallet(), onStyle:(wallet)=>editWallet(wallet),
        onRecord:(wallet)=>record(wallet:wallet),onTransfer:(wallet)=>record(wallet:wallet,transfer:true),
        onRecurring:()=>select(4),onAnalytics:()=>select(3),
         onRecurringFor:(wallet)=>setState((){subscriptionScope=wallet.name;page=4;}),
         onAnalyticsFor:(wallet)=>setState((){reportScope=wallet.name;page=3;}),
        onDetail:(wallet)=>openWalletDetail(context,wallet,summary,accountName:profileName,onStyle:()=>editWallet(wallet)),onEdit:(entry)=>record(entry:entry)),
      AnalyticsPage(key:ValueKey('report-$reportScope'),summary:summary,financing:financing,initialWallet:reportScope,wallets:wallets.map((w)=>w.name).toList(),onCalendar:()=>select(5)),
      SubscriptionsPage(key:ValueKey('subscriptions-$subscriptionScope'),rows:subscriptions,
        wallets:wallets.map((w)=>w.name).toList(),initialWallet:subscriptionScope,balances:{for(final w in wallets)w.name:summary.walletBalance(w.name)},onSave:saveSubscription,
        onActive:setActive,onDelete:deleteSubscription,onPaid:pay),
      FinanceCalendar(summary:summary,subscriptions:subscriptions,financing:financing,onBills:()=>select(7),onRecord:(date)=>record(date:date),onRecurring:()=>select(4)),
      AssistantPage(key: ValueKey(demoSession), summary: summary, budget: demoBudget,
        wallets: wallets, subscriptions: subscriptions, previewMode: true, accountName: profileName, financing: financing),
      BillSchedulePage(subscriptions:subscriptions,plans:financing,now:summary.now,
        onSubscriptions:()=>select(4),onInstallments:()=>select(9),onCalendar:()=>select(5)),
      const PageBody(children:[NfcIntro(onScan:null,onAdd:null,preview:true)]),
      FinancingPage(plans:financing,onSave:saveFinancing,onPaid:paidFinancing,onRemove:removeFinancing,
        onAssistant:()=>select(6),onRecurring:()=>select(4),preview:true,embedded:true),
    ];
    return Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(
      constraints:BoxConstraints(maxWidth:desktopLayout ? double.infinity : 430),
      child:GlassWorkspace(animateColors:animateColors,child:Column(children:[
        ColoredBox(color:Colors.transparent,
          child:Padding(padding:const EdgeInsets.fromLTRB(20,9,8,8),child:Material(type:MaterialType.transparency,child:Row(children:[
          if (page == 0 && !wide) ...[const MoneyFlowMark(size: 32), const SizedBox(width: 8)],
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(page == 0 && !wide ? 'MoneyFlow' : titles[page],maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600,letterSpacing:-.2)),
            Text(tr(context,'Mode demo · UI r24','Demo mode · UI r24'),key:const ValueKey('preview-revision'),style:Theme.of(context).textTheme.bodySmall?.copyWith(fontSize:11)),
          ])),
           if (!wide && page == 6) IconButton(tooltip:tr(context,'Kembali ke halaman sebelumnya','Return to previous page'),
             onPressed:()=>setState(()=>page=beforeAssistant),icon:const Icon(CupertinoIcons.chevron_left)),
           IconButton(onPressed:widget.onTheme,tooltip:widget.dark?'Mode terang':'Mode gelap',
            icon:Icon(widget.dark?CupertinoIcons.sun_max:CupertinoIcons.moon)),
          if(wide) IconButton(tooltip:tr(context,'Panduan pengguna','User guide'),icon:const Icon(CupertinoIcons.info_circle),onPressed:openGuide),
          if(wide) IconButton(tooltip:animateColors ? tr(context,'Matikan animasi warna','Pause color motion') : tr(context,'Aktifkan animasi warna','Enable color motion'), icon: Icon(animateColors ? CupertinoIcons.pause_circle : CupertinoIcons.play_circle),onPressed:()=>setState(()=>animateColors=!animateColors)),
          const LanguageSwitch(),
          IconButton(tooltip:tr(context,'Jelajah semua fitur','Explore all features'),
            icon:const Icon(CupertinoIcons.ellipsis),onPressed:openExplore),
          if(wide) IconButton(tooltip:'Reset data contoh',icon:const Icon(CupertinoIcons.arrow_clockwise),onPressed:()=>setState((){
            allWallets=sampleWallets();entries=sampleEntries();subscriptions=sampleSubscriptions();financing=sampleFinancing();demoBudget=2500000;demoSession++;
          })),
        ])))),
        Expanded(child:Row(children:[
          if (wide) ...[
            DesktopNavigation(labels:navPages.map((i)=>titles[i]).toList(),compact:MediaQuery.sizeOf(context).width<1100,
              icons:const [Icons.home_outlined,Icons.receipt_long_outlined,Icons.account_balance_wallet_outlined,Icons.bar_chart_outlined,
                Icons.receipt_long_outlined,Icons.repeat_rounded,Icons.credit_card_outlined,Icons.calendar_month_outlined,Icons.chat_bubble_outline,Icons.nfc],
              selected:navPages.indexOf(page),onSelect:(i)=>select(navPages[i])),
            const VerticalDivider(width:1),
          ],
          Expanded(child:Column(children:[
            Expanded(child:MotionPageStack(index:page,children:views)),
            if(!wide&&MediaQuery.viewInsetsOf(context).bottom==0)
              MobileDock(selected:page,assistantIndex:6,onSelect:select,onAdd:()=>record(),onExplore:openExplore),
          ])),
        ])),
      ])),
    ))));
  }
}
