import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../core/app_theme.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/horizontal_drag_region.dart';
import '../../profile/data/profile_photo_store.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../../financing/domain/financing_plan.dart';
import '../../wallets/domain/wallet.dart';
import 'balance_trend.dart';
import 'planning_panel.dart';

/// A cash-flow-first overview shared by the real account and isolated preview.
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

  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final dark=Theme.of(context).brightness==Brightness.dark;
    const gap=SizedBox(height:16);
    final actions=[
      (tr(context,'Catat transaksi','Record'),Icons.add_circle_outline,onAdd,0),
      (tr(context,'Transfer','Transfer'),Icons.swap_horiz_rounded,onTransfer,1),
      (tr(context,'Tagihan & cicilan','Bills'),Icons.receipt_long_outlined,onBills??onSubscriptions,2),
      (tr(context,'Cek saldo NFC','NFC balance'),Icons.contactless_outlined,onNfc,1),
      (tr(context,'Simulasi','Calculate'),Icons.calculate_outlined,onSimulation??onBills,0),
      (tr(context,'Laporan','Reports'),Icons.bar_chart_outlined,onAnalytics,0),
      (tr(context,'Langganan','Subscriptions'),Icons.repeat_rounded,onSubscriptions,1),
      (tr(context,'Kalender','Calendar'),Icons.calendar_month_outlined,onCalendar,2),
    ];
    final hero=_CashFlowCard(summary:summary,hidden:hidden,onToggle:onToggle);
    final accounts=_DashboardSurface(child:_WalletSummary(wallets:wallets,summary:summary,onOpen:onWallets));
    final quick=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Expanded(child:Text(tr(context,'Fitur utama','Quick actions'),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600))),
        if(onExplore!=null)TextButton(onPressed:onExplore,child:Text(tr(context,'Semua fitur','All features'))),
      ]),
      const SizedBox(height:5),
      LayoutBuilder(builder:(context,b){
        final columns=b.maxWidth>=790?8:4;
        final width=(b.maxWidth-7*(columns-1))/columns;
        return Wrap(spacing:7,runSpacing:7,children:[
          for(final (label,icon,action,tone) in actions)
            SizedBox(width:width,child:_FeatureTile(label:label,icon:icon,onTap:action,tone:tone)),
        ]);
      }),
    ]);
    final planning=onBills==null?null:PlanningPanel(plans:plans,hidden:hidden,onBills:onBills!,
      onSimulation:onSimulation??onBills!,onCalendar:onCalendar,onGuide:onGuide);
    final chart=_DashboardSurface(child:BalanceTrend(summary:summary,onAnalytics:onAnalytics));
    final spending=_DashboardSurface(child:_SpendingBreakdown(summary:summary,onAnalytics:onAnalytics));
    final recent=_DashboardSurface(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Aktivitas terbaru','Recent activity'),action:tr(context,'Lihat semua','View all'),onTap:onTransactions),
      TransactionList(entries:summary.sorted.take(3).toList(),onEdit:onEdit),
    ]));
    final assistant=onAssistant==null?null:_DashboardSurface(child:Row(children:[
      const MoneyFlowMark(size:36),const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('MoneyFlow AI',style:TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
        Text(tr(context,'Tanyakan catatan keuanganmu','Ask about your finances'),style:TextStyle(fontSize:12,color:c.mutedForeground)),
      ])),
      IconButton(tooltip:tr(context,'Buka Asisten','Open assistant'),onPressed:onAssistant,icon:const Icon(Icons.arrow_forward_rounded)),
    ]));
    return LayoutBuilder(builder:(context,bounds){
      final wide=bounds.maxWidth>=660;
      final greeting=AccountGreeting(displayName:accountName,photo:profilePhoto,onProfile:onProfile,showTimestamp:wide);
      Widget stack(List<Widget> children)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children);
      final privateNote=Text(tr(context,'Nominal dan grafik disembunyikan.','Amounts and charts are hidden.'),
        style:TextStyle(color:c.mutedForeground));
      if(!wide){
        return SingleChildScrollView(key:const ValueKey('moneyflow-dashboard-v5'),
          padding:EdgeInsets.only(bottom:108+MediaQuery.paddingOf(context).bottom),child:stack([
          Container(key:const ValueKey('home-overview-stage'),
            padding:const EdgeInsets.fromLTRB(16,10,16,16),
            decoration:BoxDecoration(color:MediaQuery.highContrastOf(context)?c.card:dark?const Color(0xFF203145):const Color(0xFFE5EFF8),
              borderRadius:const BorderRadius.vertical(bottom:Radius.circular(22))),
            child:stack([greeting,const SizedBox(height:13),hero])),
          Padding(padding:const EdgeInsets.fromLTRB(16,14,16,0),child:stack([
            if(!hidden)...[accounts,gap],
            quick,gap,
            if(hidden)privateNote else ...[
              if(planning!=null)...[planning,gap],
              _DashboardSurface(child:budget),gap,chart,gap,spending,gap,recent,
              if(assistant!=null)...[gap,assistant],
            ],
          ])),
        ]));
      }
      return SingleChildScrollView(key:const ValueKey('moneyflow-dashboard-v5'),
        padding:const EdgeInsets.fromLTRB(24,18,24,32),
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1350),child:stack([
          greeting,gap,
          if(hidden)hero else Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Expanded(flex:5,child:hero),const SizedBox(width:14),Expanded(flex:4,child:accounts),
          ]),
          gap,quick,gap,
          if(hidden)privateNote else Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Expanded(flex:6,child:stack([chart,gap,spending,gap,recent])),
            const SizedBox(width:16),
            Expanded(flex:4,child:stack([_DashboardSurface(child:budget),if(planning!=null)...[gap,planning],if(assistant!=null)...[gap,assistant]])),
          ]),
          gap,const CreatorCredit(),
        ]))));
    });
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({required this.summary,required this.hidden,required this.onToggle});
  final FinanceSummary summary;
  final bool hidden;
  final VoidCallback onToggle;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final income=AppTheme.incomeColor(context),expense=AppTheme.expenseColor(context);
    final previous=summary.income(summary.previousComparable)-summary.expense(summary.previousComparable);
    final change=previous==0?null:(summary.net-previous)/previous.abs()*100;
    Widget metric(String label,double amount,IconData icon,Color color)=>Expanded(child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Icon(icon,size:16,color:color),const SizedBox(width:5),
          Flexible(child:Text(label,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(color:c.mutedForeground,fontSize:12)))]),
        const SizedBox(height:5),
        FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
          child:Text(hidden?'••••••':idr(amount),style:TextStyle(color:c.foreground,fontSize:17,fontWeight:FontWeight.w600))),
      ]));
    return FrostedSurface(radius:18,tintOpacity:.97,blurSigma:12,liquid:true,
      padding:const EdgeInsets.fromLTRB(15,8,15,14),child:Material(type:MaterialType.transparency,
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Expanded(child:Text(tr(context,'Arus kas bulan ini','Monthly cash flow'),style:TextStyle(fontSize:13,fontWeight:FontWeight.w500,color:c.foreground))),
            IconButton(key:const ValueKey('dashboard-balance-privacy'),tooltip:hidden?'Tampilkan nominal ringkasan':'Sembunyikan nominal ringkasan',
              visualDensity:VisualDensity.compact,onPressed:onToggle,
              icon:Icon(hidden?Icons.visibility_off_outlined:Icons.visibility_outlined,size:20,color:c.mutedForeground)),
          ]),
          FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(hidden?'••••••':idr(summary.net),
            style:TextStyle(fontSize:34,fontWeight:FontWeight.w600,letterSpacing:-.65,color:c.foreground))),
          const SizedBox(height:7),
          if(!hidden&&change!=null)Wrap(spacing:7,runSpacing:4,crossAxisAlignment:WrapCrossAlignment.center,children:[
            Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:4),
              decoration:BoxDecoration(color:(change>=0?income:expense).withValues(alpha:.12),borderRadius:BorderRadius.circular(6)),
              child:Text('${change>=0?'+':''}${change.toStringAsFixed(1)}%',style:TextStyle(color:change>=0?income:expense,fontSize:11,fontWeight:FontWeight.w600))),
            Text(tr(context,'vs periode bulan lalu','vs comparable last month'),style:TextStyle(fontSize:11,color:c.mutedForeground)),
          ]) else Text('${monthLabel(summary.now)} ${summary.now.year}',style:TextStyle(fontSize:12,color:c.mutedForeground)),
          const SizedBox(height:12),Divider(height:1,color:c.border),const SizedBox(height:12),
          Row(children:[
            metric(tr(context,'Pemasukan','Income'),summary.monthIncome,Icons.south_west_rounded,income),
            Container(width:1,height:34,color:c.border),const SizedBox(width:12),
            metric(tr(context,'Pengeluaran','Expenses'),summary.monthExpense,Icons.north_east_rounded,expense),
          ]),
        ])));
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.label,required this.icon,required this.onTap,required this.tone});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final int tone;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final dark=Theme.of(context).brightness==Brightness.dark;
    final ink=MediaQuery.highContrastOf(context)?c.primary:(dark?
      const [Color(0xFFA9D1F5),Color(0xFF8CCAB5),Color(0xFFD8BDF6)]:
      const [Color(0xFF205C92),Color(0xFF246650),Color(0xFF674A91)])[tone];
    return Semantics(button:true,enabled:onTap!=null,child:PressMotion(enabled:onTap!=null,child:Material(
      color:c.card,borderRadius:BorderRadius.circular(12),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(12),
        child:Opacity(opacity:onTap == null ? .45 : 1,child:Container(
          decoration:BoxDecoration(border:Border.all(color:c.border),borderRadius:BorderRadius.circular(12)),
          padding:const EdgeInsets.symmetric(vertical:9,horizontal:3),child:Column(children:[
            Container(width:34,height:34,decoration:BoxDecoration(color:ink.withValues(alpha:.11),borderRadius:BorderRadius.circular(9)),
              child:Icon(icon,size:21,color:ink)),
            const SizedBox(height:5),
            SizedBox(height:32,child:Center(child:Text(label,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
              style:TextStyle(fontSize:11,height:1.2,fontWeight:FontWeight.w600,color:c.foreground)))),
          ])))))));
  }
}

class _DashboardSurface extends StatelessWidget {
  const _DashboardSurface({required this.child});
  final Widget child;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:c.card,
      borderRadius:BorderRadius.circular(15),border:Border.all(color:c.border)),child:child);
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

class _WalletSummary extends StatelessWidget {
  const _WalletSummary({required this.wallets,required this.summary,required this.onOpen});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onOpen;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Ringkasan dompet','Wallet overview'),action:tr(context,'Lihat semua','View all'),onTap:onOpen),
      Row(children:[
        Container(width:38,height:38,decoration:BoxDecoration(color:c.accent,borderRadius:BorderRadius.circular(10)),
          child:Icon(Icons.account_balance_wallet_outlined,color:c.primary,size:21)),
        const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(tr(context,'Total saldo tercatat','Total recorded balance'),style:TextStyle(fontSize:11,color:c.mutedForeground)),
          FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(idr(summary.balance),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w600))),
        ])),
      ]),
      const SizedBox(height:10),
      if(wallets.isEmpty)Text(tr(context,'Belum ada dompet.','No wallets yet.'),style:TextStyle(color:c.mutedForeground,fontSize:12))
      else HorizontalDragRegion(child:SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
        for(final wallet in wallets)Padding(padding:const EdgeInsets.only(right:7),child:Material(color:c.muted,borderRadius:BorderRadius.circular(10),
          child:InkWell(onTap:onOpen,borderRadius:BorderRadius.circular(10),child:SizedBox(width:124,child:Padding(padding:const EdgeInsets.all(9),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[
                Icon(wallet.type=='Bank'?Icons.account_balance_outlined:Icons.account_balance_wallet_outlined,size:15,color:c.primary),
                const SizedBox(width:5),Expanded(child:Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600))),
              ]),
              const SizedBox(height:6),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
                child:Text(idr(summary.walletBalance(wallet.name)),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600))),
            ])))))),
        IconButton(tooltip:tr(context,'Buka dompet','Open wallets'),onPressed:onOpen,icon:const Icon(Icons.chevron_right_rounded)),
      ]))),
    ]);
  }
}

class _SpendingBreakdown extends StatelessWidget {
  const _SpendingBreakdown({required this.summary,required this.onAnalytics});
  final FinanceSummary summary;
  final VoidCallback onAnalytics;
  static const palette=[Color(0xFF799FE7),Color(0xFF9B8BD8),Color(0xFF64B6B1),Color(0xFFE0B16E),Color(0xFF9BA9C5)];
  @override Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    final data=summary.categories.entries.toList();
    final total=data.fold<double>(0,(s,e)=>s+e.value);
    final categories=<MapEntry<String,double>>[
      ...data.take(4),
      if(data.length>4)MapEntry(tr(context,'Lainnya','Other'),data.skip(4).fold<double>(0,(s,e)=>s+e.value)),
    ];
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Ringkasan pengeluaran','Spending breakdown'),action:tr(context,'Analitik','Analytics'),onTap:onAnalytics),
      Text('${monthLabel(summary.now)} ${summary.now.year}',style:TextStyle(color:colors.mutedForeground,fontSize:11)),
      const SizedBox(height:12),
      if(total<=0)Padding(padding:const EdgeInsets.symmetric(vertical:15),child:Text(tr(context,'Belum ada pengeluaran bulan ini.','No spending recorded this month.'),style:TextStyle(color:colors.mutedForeground,fontSize:13)))
      else Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
        SizedBox(width:106,height:106,child:Stack(alignment:Alignment.center,children:[
          Positioned.fill(child:RepaintBoundary(child:TweenAnimationBuilder<double>(
            tween:Tween(begin:0.0,end:1.0),duration:motionDuration(context,650),curve:Curves.easeOutCubic,
            builder:(context,value,_)=>CustomPaint(painter:_DonutPainter(categories.map((e)=>e.value/total).toList(),palette,value))))),
          SizedBox(width:72,child:Column(mainAxisSize:MainAxisSize.min,children:[
            Text(tr(context,'Total','Total'),style:TextStyle(color:colors.mutedForeground,fontSize:10)),
            FittedBox(fit:BoxFit.scaleDown,child:Text(idr(total),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w700))),
          ])),
        ])),
        const SizedBox(width:13),
        Expanded(child:Column(children:[
          for(var i=0;i<categories.length;i++) Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[
            Container(width:8,height:8,decoration:BoxDecoration(color:palette[i],shape:BoxShape.circle)),
            const SizedBox(width:6),
            Expanded(child:Text(categories[i].key,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11))),
            Text('${(categories[i].value/total*100).toStringAsFixed(0)}%',style:TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:colors.mutedForeground)),
          ])),
        ])),
      ]),
    ]);
  }
}
class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.fractions,this.colors,this.progress);
  final List<double> fractions;
  final List<Color> colors;
  final double progress;
  @override void paint(Canvas canvas,Size size){
    final radius=math.min(size.width,size.height)/2-8;
    if(radius<=0){return;}
    final rect=Rect.fromCircle(center:size.center(Offset.zero),radius:radius);
    var start=-math.pi/2;
    for(var i=0;i<fractions.length;i++){
      final angle=fractions[i]*2*math.pi*progress;
      canvas.drawArc(rect,start,angle,false,Paint()..color=colors[i]..style=PaintingStyle.stroke..strokeWidth=13);
      start+=angle;
    }
  }
  @override bool shouldRepaint(covariant _DonutPainter old)=>old.progress!=progress||old.fractions.length!=fractions.length||
    List.generate(fractions.length,(i)=>i).any((i)=>i>=old.fractions.length||old.fractions[i]!=fractions[i]);
}
