import 'dart:ui' show FontFeature;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../core/app_theme.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../../profile/data/profile_photo_store.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../../financing/domain/financing_plan.dart';
import '../../wallets/domain/wallet.dart';
import 'balance_trend.dart';
import 'planning_panel.dart';

/// Shared overview. Information, not decorative tiles, determines the layout.
class FinanceDashboard extends StatelessWidget {
  const FinanceDashboard({super.key,required this.summary,required this.wallets,
    required this.plans,required this.hidden,required this.onToggle,
    required this.budget,required this.onAdd,required this.onWallets,
    required this.onTransactions,required this.onAnalytics,required this.onSubscriptions,
    this.accountName,this.onTransfer,this.onBills,this.onSimulation,this.onCalendar,
    this.onAssistant,this.onGuide,this.onEdit,this.profilePhoto,this.onProfile,this.onExplore,this.onNfc});
  final FinanceSummary summary;
  final List<Wallet> wallets;
  final List<FinancingPlan>? plans;
  final bool hidden;
  final Widget budget;
  final String? accountName;
  final ProfilePhoto? profilePhoto;
  final VoidCallback? onProfile;
  final VoidCallback onToggle,onAdd,onWallets,onTransactions,onAnalytics,onSubscriptions;
  final VoidCallback? onTransfer,onBills,onSimulation,onCalendar,onAssistant,onGuide,onExplore,onNfc;
  final ValueChanged<FinanceEntry>? onEdit;

  @override
  Widget build(BuildContext context) {
    final c = ShadTheme.of(context).colorScheme;
    const gap = SizedBox(height: 20);
    final actions = [
      (tr(context,'Catat transaksi','Record'),Icons.add_rounded,onAdd),
      (tr(context,'Transfer','Transfer'),Icons.swap_horiz_rounded,onTransfer),
      (tr(context,'Tagihan','Bills'),Icons.receipt_long_outlined,onBills??onSubscriptions),
      (tr(context,'Cek saldo NFC','NFC balance'),Icons.contactless_outlined,onNfc),
      (tr(context,'Simulasi','Calculate'),Icons.calculate_outlined,onSimulation??onBills),
      (tr(context,'Laporan','Reports'),Icons.bar_chart_outlined,onAnalytics),
      (tr(context,'Langganan','Subscriptions'),Icons.repeat_rounded,onSubscriptions),
      (tr(context,'Kalender','Calendar'),Icons.calendar_month_outlined,onCalendar),
    ];
    final overview = _Overview(summary:summary,hidden:hidden,onToggle:onToggle);
    final accounts = _WalletSummary(wallets:wallets,summary:summary,onOpen:onWallets);
    final chart = BalanceTrend(summary:summary,onAnalytics:onAnalytics);
    final spending = _SpendingBreakdown(summary:summary,onAnalytics:onAnalytics);
    final recent = Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Aktivitas terbaru','Recent activity'),action:tr(context,'Lihat semua','View all'),onTap:onTransactions),
      TransactionList(entries:summary.sorted.take(4).toList(),onEdit:onEdit),
    ]);
    final planning=onBills==null?null:PlanningPanel(plans:plans,hidden:hidden,onBills:onBills!,
      onSimulation:onSimulation??onBills!,onCalendar:onCalendar,onGuide:onGuide);
    final assistant=onAssistant==null?null:TextButton.icon(
      onPressed:onAssistant,icon:const Icon(Icons.chat_bubble_outline,size:19),
      label:Text(tr(context,'Tanya MoneyFlow AI','Ask MoneyFlow AI')));
    return LayoutBuilder(builder:(context,bounds){
      final desktop=bounds.maxWidth>=920;
      final mobile=bounds.maxWidth<660;
      final greeting=AccountGreeting(displayName:accountName,photo:profilePhoto,onProfile:onProfile,
        showTimestamp:true,showDailyMessage:false);
      Widget stack(List<Widget> children)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children);
      Widget section(Widget content)=>_Section(child:content);
      final privateNote=Padding(padding:const EdgeInsets.symmetric(vertical:24),
        child:Text(tr(context,'Nominal dan grafik disembunyikan.','Amounts and charts are hidden.'),
          style:TextStyle(color:c.mutedForeground,fontSize:13)));
      final quick=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        _PanelTitle(tr(context,'Fitur utama','Quick actions'),action:tr(context,'Semua fitur','All features'),
          onTap:onExplore??onWallets),
        const SizedBox(height:8),
        LayoutBuilder(builder:(context,b){
          if(!mobile){
            return Wrap(spacing:8,runSpacing:8,children:[
              for(var i=0;i<actions.length;i++)
                _Action(label:actions[i].$1,icon:actions[i].$2,onTap:actions[i].$3,primary:i==0),
            ]);
          }
          final width=(b.maxWidth-18)/4;
          return Column(children:[
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              for(var i=0;i<4;i++)
                SizedBox(width:width,child:_Action(label:actions[i].$1,icon:actions[i].$2,
                  onTap:actions[i].$3,primary:i==0,vertical:true)),
            ]),
            const SizedBox(height:12),
            Row(children:[
              for(var i=4;i<6;i++)Expanded(child:_Action(label:actions[i].$1,icon:actions[i].$2,onTap:actions[i].$3,secondary:true)),
            ]),
            Row(children:[
              for(var i=6;i<8;i++)Expanded(child:_Action(label:actions[i].$1,icon:actions[i].$2,onTap:actions[i].$3,secondary:true)),
            ]),
          ]);
        }),
      ]);
      return SingleChildScrollView(
        key:const ValueKey('moneyflow-dashboard-v5'),
        padding:EdgeInsets.fromLTRB(mobile?18:30,mobile?14:24,mobile?18:30,mobile?110:30),
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1280),
          child:stack([
            greeting,const SizedBox(height:20),
            if(desktop) ...[
              Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Expanded(flex:7,child:stack([
                  overview,gap,quick,
                  if(!hidden)...[gap,section(chart),gap,section(recent),gap,section(spending)],
                ])),
                const SizedBox(width:28),
                Expanded(flex:4,child:stack([
                  if(hidden)privateNote else ...[
                    section(accounts),gap,section(budget),
                    if(planning!=null)...[gap,planning],
                    if(assistant!=null)...[gap,assistant],
                  ],
                ])),
              ]),
            ]else ...[
              overview,gap,quick,gap,
              if(hidden)privateNote else ...[
                section(accounts),gap,section(budget),gap,
                if(planning!=null)...[planning,gap],
                section(chart),gap,section(recent),gap,section(spending),
                if(assistant!=null)...[gap,assistant],
              ],
            ],
          ]),
        )),
      );
    });
  }
}

const _figures = [FontFeature.tabularFigures()];

class _Overview extends StatelessWidget {
  const _Overview({required this.summary,required this.hidden,required this.onToggle});
  final FinanceSummary summary;
  final bool hidden;
  final VoidCallback onToggle;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    String amount(double value)=>hidden?'••••••':idr(value);
    Widget metric(String label,double value,Color ink,IconData icon)=>Expanded(
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Icon(icon,color:ink,size:16),const SizedBox(width:5),
          Flexible(child:Text(label,maxLines:1,overflow:TextOverflow.ellipsis,
            style:TextStyle(fontSize:12,color:c.mutedForeground)))]),
        const SizedBox(height:7),
        FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
          child:Text(amount(value),style:TextStyle(fontSize:19,fontWeight:FontWeight.w600,
            fontFeatures:_figures,color:c.foreground))),
      ]));
    return Material(
      key:const ValueKey('home-overview-stage'),
      color:c.card,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12),side:BorderSide(color:c.border)),
      child:Padding(padding:const EdgeInsets.fromLTRB(17,12,17,18),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Expanded(child:Text(tr(context,'Total saldo tercatat','Total recorded balance'),
              style:TextStyle(fontSize:13,color:c.mutedForeground))),
            IconButton(key:const ValueKey('dashboard-balance-privacy'),
              tooltip:hidden?'Tampilkan nominal ringkasan':'Sembunyikan nominal ringkasan',
              onPressed:onToggle,icon:Icon(hidden?Icons.visibility_off_outlined:Icons.visibility_outlined,
                size:20,color:c.mutedForeground)),
          ]),
          FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
            child:Text(amount(summary.balance),style:TextStyle(fontSize:36,fontWeight:FontWeight.w600,
              fontFeatures:_figures,letterSpacing:-.8,color:c.foreground))),
          const SizedBox(height:17),
          Divider(height:1,color:c.border),
          const SizedBox(height:15),
          Row(children:[
            Expanded(child:Text(tr(context,'Arus kas bulan ini','Monthly cash flow'),
              style:TextStyle(fontSize:13,color:c.mutedForeground))),
            Flexible(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerRight,
              child:Text(amount(summary.net),style:TextStyle(fontSize:17,fontWeight:FontWeight.w600,
                fontFeatures:_figures,color:c.foreground)))),
          ]),
          const SizedBox(height:6),
          Text('${monthLabel(summary.now)} ${summary.now.year}',style:TextStyle(fontSize:11,color:c.mutedForeground)),
          const SizedBox(height:16),
          Row(children:[
            metric(tr(context,'Pemasukan','Income'),summary.monthIncome,AppTheme.incomeColor(context),Icons.south_west_rounded),
            Container(width:1,height:39,color:c.border,margin:const EdgeInsets.only(right:14)),
            metric(tr(context,'Pengeluaran','Expenses'),summary.monthExpense,AppTheme.expenseColor(context),Icons.north_east_rounded),
          ]),
        ]),
      ),
    );
  }
}

class _Action extends StatelessWidget{
  const _Action({required this.label,required this.icon,required this.onTap,
    this.primary=false,this.vertical=false,this.secondary=false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary,vertical,secondary;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final fg=onTap==null?c.mutedForeground.withValues(alpha:.6):c.foreground;
    if(vertical){
      return PressMotion(enabled:onTap!=null,child:Material(type:MaterialType.transparency,
        child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(8),child:Padding(
          padding:const EdgeInsets.symmetric(vertical:4),child:Column(children:[
            Container(width:46,height:46,decoration:BoxDecoration(
              color:primary?c.primary:c.muted,borderRadius:BorderRadius.circular(12)),
              child:Icon(icon,size:23,color:primary?c.primaryForeground:fg)),
            const SizedBox(height:8),
            SizedBox(height:32,child:Center(child:Text(label,textAlign:TextAlign.center,maxLines:2,
              style:TextStyle(fontSize:11,height:1.2,color:fg,fontWeight:FontWeight.w500)))),
          ]),
        ))));
    }
    if(primary&&!secondary){
      return FilledButton.icon(onPressed:onTap,icon:Icon(icon,size:18),label:Text(label),
        style:FilledButton.styleFrom(minimumSize:const Size(0,40),
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(8))));
    }
    return TextButton.icon(onPressed:onTap,icon:Icon(icon,size:17),label:Text(label,maxLines:1,overflow:TextOverflow.ellipsis),
      style:TextButton.styleFrom(foregroundColor:fg,minimumSize:const Size(0,40),
        padding:const EdgeInsets.symmetric(horizontal:9,vertical:8),
        alignment:Alignment.centerLeft,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(8)),
        side:secondary?null:BorderSide(color:c.border)));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child});
  final Widget child;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Divider(height:1,color:c.border),const SizedBox(height:12),child,
    ]);
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.title,{required this.action,required this.onTap});
  final String title,action;
  final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Row(children:[
    Expanded(child:Text(title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600))),
    TextButton(onPressed:onTap,style:TextButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:5),
      minimumSize:const Size(44,36)),child:Text(action,style:const TextStyle(fontSize:12))),
  ]);
}

class _WalletSummary extends StatelessWidget{
  const _WalletSummary({required this.wallets,required this.summary,required this.onOpen});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onOpen;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Dompet saya','My wallets'),action:tr(context,'Lihat semua','View all'),onTap:onOpen),
      if(wallets.isEmpty)Text(tr(context,'Belum ada dompet.','No wallets yet.'),style:TextStyle(color:c.mutedForeground)),
      for(final wallet in wallets.take(3)) ...[
        Material(type:MaterialType.transparency,child:InkWell(onTap:onOpen,
          borderRadius:BorderRadius.circular(8),child:Padding(padding:const EdgeInsets.symmetric(vertical:11),child:Row(children:[
            Container(width:33,height:33,decoration:BoxDecoration(color:c.muted,borderRadius:BorderRadius.circular(8)),
              child:Icon(wallet.type=='Bank'?Icons.account_balance_outlined:Icons.account_balance_wallet_outlined,
                color:c.mutedForeground,size:18)),
            const SizedBox(width:10),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w500)),
              Text(wallet.type,style:TextStyle(fontSize:11,color:c.mutedForeground)),
            ])),
            const SizedBox(width:8),
            Flexible(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerRight,
              child:Text(idr(summary.walletBalance(wallet.name)),style:const TextStyle(fontSize:14,fontFeatures:_figures,fontWeight:FontWeight.w600)))),
            const SizedBox(width:5),Icon(Icons.chevron_right_rounded,size:17,color:c.mutedForeground),
          ])))),
        Divider(height:1,color:c.border),
      ],
      if(wallets.length>3)Align(alignment:Alignment.centerLeft,child:TextButton(
        onPressed:onOpen,child:Text('+${wallets.length-3} dompet lainnya'))),
    ]);
  }
}

class _SpendingBreakdown extends StatelessWidget{
  const _SpendingBreakdown({required this.summary,required this.onAnalytics});
  final FinanceSummary summary;
  final VoidCallback onAnalytics;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final total=summary.monthExpense;
    final data=summary.categories.entries.toList();
    final categories=<MapEntry<String,double>>[
      ...data.take(4),
      if(data.length>4)MapEntry(tr(context,'Lainnya','Other'),data.skip(4).fold<double>(0,(s,e)=>s+e.value)),
    ];
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Pengeluaran per kategori','Spending by category'),
        action:tr(context,'Analitik','Analytics'),onTap:onAnalytics),
      if(total<=0)Padding(padding:const EdgeInsets.symmetric(vertical:12),
        child:Text(tr(context,'Belum ada pengeluaran bulan ini.','No spending recorded this month.'),
          style:TextStyle(color:c.mutedForeground,fontSize:13)))
      else for(final row in categories)Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Column(children:[
        Row(children:[
          Expanded(child:Text(row.key,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:13))),
          Text(idr(row.value),style:const TextStyle(fontSize:13,fontFeatures:_figures,fontWeight:FontWeight.w500)),
          const SizedBox(width:10),
          SizedBox(width:42,child:Text('${(100*row.value/total).toStringAsFixed(0)}%',textAlign:TextAlign.end,
            style:TextStyle(fontSize:12,color:c.mutedForeground))),
        ]),
        const SizedBox(height:7),
        ClipRRect(borderRadius:BorderRadius.circular(3),child:LinearProgressIndicator(
          minHeight:5,value:(row.value/total).clamp(0.0,1.0).toDouble(),
          backgroundColor:c.muted,color:c.primary)),
      ])),
    ]);
  }
}
