import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';
import '../../profile/data/profile_photo_store.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/flow_glyph.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/moneyflow_language.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../../financing/domain/financing_plan.dart';
import '../../wallets/domain/wallet.dart';
import 'balance_trend.dart';
import 'planning_panel.dart';

/// One data-driven dashboard for both authenticated and demo workspaces.
class FinanceDashboard extends StatelessWidget {
  const FinanceDashboard({super.key,required this.summary,required this.wallets,
    required this.plans,required this.hidden,required this.onToggle,
    required this.budget,required this.onAdd,required this.onWallets,
    required this.onTransactions,required this.onAnalytics,required this.onSubscriptions,
    this.accountName,this.onTransfer,this.onBills,this.onSimulation,this.onCalendar,
    this.onAssistant,this.onGuide,this.onEdit,this.profilePhoto,this.onProfile,this.onExplore});
  final FinanceSummary summary;
  final List<Wallet> wallets;
  final List<FinancingPlan>? plans;
  final bool hidden;
  final Widget budget;
  final String? accountName;
  final ProfilePhoto? profilePhoto;
  final VoidCallback? onProfile;
  final VoidCallback onToggle,onAdd,onWallets,onTransactions,onAnalytics,onSubscriptions;
  final VoidCallback? onTransfer,onBills,onSimulation,onCalendar,onAssistant,onGuide,onExplore;
  final ValueChanged<FinanceEntry>? onEdit;
  @override
  Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    final due=plans==null?null:dueWithin(plans!,summary.now,7);
    final obligations=plans?.where((p)=>!p.complete).length;
    final amounts=<_Number>[
      _Number(tr(context,'Pemasukan bulan ini','Monthly income'),summary.monthIncome,Icons.south_west_rounded,const Color(0xFF70BDA6)),
      _Number(tr(context,'Pengeluaran bulan ini','Monthly spending'),summary.monthExpense,Icons.north_east_rounded,const Color(0xFFD9979D)),
      _Number(tr(context,'Tagihan H-7 + lewat tempo','Due in 7 days + overdue'),due?.toDouble(),Icons.event_outlined,const Color(0xFFB4B8F1),onTap:onBills),
    ];
    Widget gap()=>const SizedBox(height:16);
    Widget actions(bool desktop)=>Material(type:MaterialType.transparency,child:Row(children:[
      if(desktop)_Shortcut(tr(context,'Catat','Record'),Icons.add_rounded,onAdd,primary:true),
      _Shortcut(tr(context,'Transfer','Transfer'),Icons.swap_horiz_rounded,onTransfer),
      _Shortcut(tr(context,'Simulasi','Calculate'),Icons.calculate_outlined,onSimulation??onBills),
      _Shortcut(tr(context,'Kalender','Calendar'),Icons.calendar_month_outlined,onCalendar??onBills),
      _Shortcut(tr(context,'Laporan','Reports'),Icons.bar_chart_outlined,onAnalytics),
    ]));
    final spending=_DashboardSurface(child:_SpendingBreakdown(summary:summary,onAnalytics:onAnalytics));
    final trend=_DashboardSurface(child:BalanceTrend(summary:summary,onAnalytics:onAnalytics));
    final accounts=_DashboardSurface(child:_AccountGrid(wallets:wallets,summary:summary,onOpen:onWallets));
    final recentBody=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Aktivitas terbaru','Recent activity'),action:tr(context,'Lihat semua','View all'),onTap:onTransactions),
      const SizedBox(height:4),
      TransactionList(entries:summary.sorted.take(3).toList(),onEdit:onEdit),
    ]);
    final recent=_DashboardSurface(child:recentBody);
    final quickFeatures=[
      _HomeFeature(tr(context,'Transfer','Transfer'),Icons.swap_horiz_rounded,onTransfer,0),
      _HomeFeature(tr(context,'Tagihan','Bills'),Icons.receipt_long_outlined,onBills,1),
      _HomeFeature(tr(context,'Simulasi','Calculate'),Icons.calculate_outlined,onSimulation??onBills,0),
      _HomeFeature(tr(context,'Laporan','Reports'),Icons.bar_chart_outlined,onAnalytics,2),
    ];
    final mobileRecent=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Aktivitas terbaru','Recent activity'),action:tr(context,'Lihat semua','View all'),onTap:onTransactions),
      TransactionList(entries:summary.sorted.take(1).toList(),onEdit:onEdit),
    ]);
    final categories=summary.categories;
    final top=categories.isEmpty?null:categories.entries.first;
    final assist=FrostedSurface(radius:18,tintOpacity:.76,blurSigma:16,
      padding:const EdgeInsets.fromLTRB(14,12,14,12),child:Material(type:MaterialType.transparency,
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            const MoneyFlowMark(size:34),const SizedBox(width:10),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('MoneyFlow AI',style:TextStyle(fontSize:16,fontWeight:FontWeight.w600)),
              Text(tr(context,'Ringkasan dari catatanmu','Summary from your records'),
                style:TextStyle(fontSize:12,color:colors.mutedForeground)),
            ])),
            if(onAssistant!=null) IconButton(onPressed:onAssistant,
              tooltip:tr(context,'Buka Asisten','Open assistant'),icon:const Icon(Icons.arrow_forward_rounded,size:21)),
          ]),
          const SizedBox(height:10),
          if(top!=null) Text(tr(context,
            'Pengeluaran terbesar bulan ini: ${top.key} · ${idr(top.value)}.',
            'Top spending category this month: ${top.key} · ${idr(top.value)}.'),
            style:const TextStyle(fontSize:13,height:1.4))
          else Text(tr(context,'Catat transaksi untuk mendapatkan ringkasan pengeluaran.',
            'Record transactions to get a spending summary.'),style:const TextStyle(fontSize:13,height:1.4)),
          if(due!=null&&due>0) Padding(padding:const EdgeInsets.only(top:6),child:Text(
            tr(context,'Tagihan 7 hari ke depan + lewat tempo: ${idr(due)}.',
              'Due in 7 days + overdue: ${idr(due)}.'),style:const TextStyle(fontSize:13,height:1.4))),
          if(onAssistant!=null)...[
            const SizedBox(height:10),
            ShadButton.outline(expands:true,height:39,onPressed:onAssistant,
              leading:const Icon(Icons.chat_bubble_outline,size:17),
              child:Text(tr(context,'Tanya MoneyFlow AI','Ask MoneyFlow AI'))),
          ],
        ])));
    final planning=onBills==null?null:PlanningPanel(plans:plans,hidden:hidden,onBills:onBills!,
      onSimulation:onSimulation??onBills!,onCalendar:onCalendar,onGuide:onGuide);
    return LayoutBuilder(builder:(context,bounds){
      final wide=bounds.maxWidth>=940;
      final medium=bounds.maxWidth>=660;
      final hero=_BalanceHero(summary:summary,hidden:hidden,onToggle:onToggle,metrics:amounts,wide:medium,obligations:obligations);
      Widget group(List<Widget> children)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children);
      final greeting=Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
        Expanded(child:AccountGreeting(displayName:accountName,photo:profilePhoto,onProfile:onProfile,showTimestamp:medium)),
        if(medium&&onGuide!=null)IconButton(onPressed:onGuide,tooltip:tr(context,'Panduan pengguna','User guide'),icon:const Icon(Icons.help_outline_rounded,size:20)),
      ]);
      final more=Material(type:MaterialType.transparency,child:ExpansionTile(
        key:const ValueKey('dashboard-more'),tilePadding:EdgeInsets.zero,childrenPadding:const EdgeInsets.only(bottom:16),
        expansionAnimationStyle:AnimationStyle(duration:motionDuration(context,340),
          reverseDuration:motionDuration(context,240),curve:Curves.easeOutCubic,reverseCurve:Curves.easeInOut),
        title:Text(tr(context,'Anggaran & ringkasan','Budget & insights'),
          style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
        subtitle:Text(tr(context,'Anggaran, grafik, dan arus kas','Budget, charts and cash flow'),
          style:TextStyle(fontSize:12,color:colors.mutedForeground)),
        children:[budget,gap(),Row(children:[
          Expanded(child:Text(tr(context,'Arus kas bersih','Net cash flow'))),
          Flexible(child:Text(idr(summary.net),textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w600))),
        ]),gap(),accounts,gap(),spending,gap(),trend,
          if(planning!=null)...[gap(),planning],
          if(onAssistant!=null)...[gap(),assist],
        ]));
      if(!medium){
        final dark=Theme.of(context).brightness==Brightness.dark;
        final highContrast=MediaQuery.highContrastOf(context);
        final stage=highContrast?colors.card:dark?const Color(0xFF1B2D40):const Color(0xFFE5EFF8);
        return ListView(key:const ValueKey('moneyflow-dashboard-v5'),padding:EdgeInsets.only(bottom:112+MediaQuery.paddingOf(context).bottom),children:[
          // One distinct banking overview, rather than a stack of unrelated cards.
          Container(key:const ValueKey('home-overview-stage'),padding:const EdgeInsets.fromLTRB(20,12,20,18),
            decoration:BoxDecoration(color:stage,borderRadius:const BorderRadius.vertical(bottom:Radius.circular(26))),
            child:group([greeting,const SizedBox(height:16),hero])),
          Padding(padding:const EdgeInsets.fromLTRB(20,18,20,0),child:group([
            _HomeFeatureGrid(features:quickFeatures,onExplore:onExplore),
            const SizedBox(height:24),
            if(hidden)...[
              ?planning,
              Text(tr(context,'Nominal dan grafik disembunyikan.','Amounts and charts are hidden.'),style:TextStyle(color:colors.mutedForeground)),
            ]else...[
              Material(type:MaterialType.transparency,child:mobileRecent),
              const SizedBox(height:14),const Divider(height:1),more,
            ],
          ])),
        ]);
      }
      return ListView(key:const ValueKey('moneyflow-dashboard-v5'),
        padding:const EdgeInsets.fromLTRB(24,16,24,32),children:[
          Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1450),child:group([
            greeting,const SizedBox(height:18),hero,const SizedBox(height:12),actions(true),const SizedBox(height:24),
            if(hidden)...[
              ?planning,gap(),
              Text(tr(context,'Nominal dan grafik disembunyikan.','Amounts and charts are hidden.'),style:TextStyle(color:colors.mutedForeground)),
            ]else Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Expanded(flex:wide?7:1,child:group([recent,gap(),accounts,gap(),spending,gap(),trend])),
              const SizedBox(width:14),
              Expanded(flex:wide?5:1,child:group([_DashboardSurface(child:budget),gap(),if(planning!=null)...[planning,gap()],assist])),
            ]),
            const SizedBox(height:18),const CreatorCredit(),
          ]))),
        ]);
    });
  }
}

class _HomeFeature {
  const _HomeFeature(this.label,this.icon,this.onTap,this.tone);
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final int tone;
}

/// Compact banking shortcuts: the icon tile is the accent, not another card.
class _HomeFeatureGrid extends StatelessWidget {
  const _HomeFeatureGrid({required this.features,this.onExplore});
  final List<_HomeFeature> features;
  final VoidCallback? onExplore;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final dark=Theme.of(context).brightness==Brightness.dark;
    final highContrast=MediaQuery.highContrastOf(context);
    const darkTiles=[Color(0xFF2A4864),Color(0xFF57472F),Color(0xFF254D49)];
    const lightTiles=[Color(0xFFE2EEFC),Color(0xFFF6EAD7),Color(0xFFDBF0E9)];
    const lightInk=[Color(0xFF205C92),Color(0xFF79521B),Color(0xFF236758)];
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Expanded(child:Text(tr(context,'Fitur utama','Quick actions'),
          style:const TextStyle(fontSize:17,fontWeight:FontWeight.w600,letterSpacing:-.2))),
        if(onExplore!=null) TextButton(onPressed:onExplore,
          style:TextButton.styleFrom(minimumSize:const Size(44,44),
            padding:const EdgeInsets.symmetric(horizontal:6)),
          child:Row(mainAxisSize:MainAxisSize.min,children:[
            Text(tr(context,'Semua fitur','All features'),style:const TextStyle(fontSize:13)),
            const SizedBox(width:3),const Icon(Icons.chevron_right_rounded,size:17),
          ])),
      ]),
      const SizedBox(height:8),
      LayoutBuilder(builder:(context,bounds){
        final columns=bounds.maxWidth<250?2:4;
        final width=(bounds.maxWidth-8*(columns-1))/columns;
        return Material(type:MaterialType.transparency,child:Wrap(
          spacing:8,runSpacing:12,children:[
            for(final feature in features)
              SizedBox(width:width,child:Semantics(button:true,enabled:feature.onTap!=null,
                child:PressMotion(enabled:feature.onTap!=null,child:InkWell(
                  key:ValueKey('home-feature-${feature.icon.codePoint}'),
                  onTap:feature.onTap,borderRadius:BorderRadius.circular(13),
                  child:Opacity(opacity:feature.onTap == null ? .42 : 1,
                    child:Padding(padding:const EdgeInsets.symmetric(vertical:6,horizontal:2),child:Column(children:[
                      Container(width:50,height:50,decoration:BoxDecoration(
                        color:highContrast?c.primary:(dark?darkTiles:lightTiles)[feature.tone],
                        shape:BoxShape.circle),
                        child:Center(child:FlowGlyph.fromMaterial(feature.icon,size:24,
                          color:highContrast?c.primaryForeground:dark?[const Color(0xFFB9DCFF),const Color(0xFFFFD99B),const Color(0xFFA5E6CF)][feature.tone]:lightInk[feature.tone]))),
                      const SizedBox(height:9),
                      Text(feature.label,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,
                        style:const TextStyle(fontSize:12,fontWeight:FontWeight.w500,height:1.2)),
                    ]))))))),
          ],
        ));
      }),
    ]);
  }
}

class _Number {
  const _Number(this.label,this.value,this.icon,this.color,{this.onTap});
  final String label;
  final double? value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
}
class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.summary,required this.hidden,required this.onToggle,
    required this.metrics,required this.wide,required this.obligations});
  final FinanceSummary summary;
  final bool hidden,wide;
  final VoidCallback onToggle;
  final List<_Number> metrics;
  final int? obligations;
  @override Widget build(BuildContext context){
    const ink=Color(0xFFF2F6FF),muted=Color(0xFFB8C7E4);
    final scheme=ShadTheme.of(context).colorScheme;
    final amount=hidden?'••••••':idr(summary.balance);
    final balance=GlassHero(radius: 18, padding:const EdgeInsets.fromLTRB(18,5,18,16),child:Column(
        crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Expanded(child:Text(tr(context,'Total saldo tercatat','Recorded balance'),style:const TextStyle(color:muted,fontSize:12))),
            IconButton(key:const ValueKey('dashboard-balance-privacy'),onPressed:onToggle,tooltip:hidden?'Tampilkan nominal ringkasan':'Sembunyikan nominal ringkasan',
              color:muted,visualDensity:VisualDensity.compact,icon:Icon(hidden?Icons.visibility_off_outlined:Icons.visibility_outlined,size:19)),
          ]),
          FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
            child:Text(amount,style:TextStyle(color:ink,fontWeight:FontWeight.w600,fontSize:wide?29:33,letterSpacing:-.8))),
          const SizedBox(height:8),
          if(!wide)...[
            const Divider(color:Color(0xFF526485),height:1),
            const SizedBox(height:10),
            Row(children:[for(final m in metrics.take(2)) Expanded(child:Padding(
              padding:const EdgeInsets.only(right:6),
              child:_MetricContent(metric:m,hidden:hidden,darkHero:true)))]),
            const SizedBox(height:9),
          ],
          if(wide) Row(children:[
            Expanded(child:Text(tr(context,'Arus kas bersih','Net cash flow'),style:const TextStyle(color:muted,fontSize:11))),
            Flexible(child:Text(hidden?'••••••':idr(summary.net),textAlign:TextAlign.end,
              style:const TextStyle(color:ink,fontWeight:FontWeight.w600,fontSize:13))),
          ]),
        ]));
    if(!wide){
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        balance,
        if(!hidden&&(metrics.last.value==null||metrics.last.value!>0))...[
        const SizedBox(height:8),
        Material(type:MaterialType.transparency,child:InkWell(
          onTap:metrics.last.onTap,borderRadius:BorderRadius.circular(10),child:Padding(padding:const EdgeInsets.symmetric(horizontal:2,vertical:8),child:Row(children:[
            Icon(Icons.event_outlined,color:scheme.primary,size:20),const SizedBox(width:9),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(tr(context,'Tagihan terdekat','Upcoming bills'),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600)),
              if(obligations!=null)Text(tr(context,'7 hari + terlambat','7 days + overdue'),style:TextStyle(fontSize:11,color:scheme.mutedForeground)),
            ])),
            Flexible(child:Text(hidden?'••••••':metrics.last.value==null?'—':idr(metrics.last.value!),
              textAlign:TextAlign.end,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w700))),
            const SizedBox(width:4),Icon(Icons.chevron_right,color:scheme.mutedForeground,size:18),
          ])))),
        ],
      ]);
    }
    return Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Expanded(flex:5,child:balance),
      for(final m in metrics)...[
        const SizedBox(width:10),
        Expanded(flex:4,child:_DashboardSurface(padding:const EdgeInsets.all(13),child:InkWell(
          onTap:m.onTap,borderRadius:BorderRadius.circular(10),child:SizedBox(height:99,
            child:_MetricContent(metric:m,hidden:hidden))))),
      ],
    ]);
  }
}
class _MetricContent extends StatelessWidget {
  const _MetricContent({required this.metric,required this.hidden,this.darkHero=false});
  final _Number metric;
  final bool hidden,darkHero;
  @override Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Row(children:[
        Icon(metric.icon,size:15,color:darkHero?metric.color:colors.primary),
        const SizedBox(width:5),
        Expanded(child:Text(metric.label,maxLines:2,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:11,color:darkHero?const Color(0xFFB8C7E4):colors.mutedForeground))),
      ]),
      const SizedBox(height:7),
      FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
        child:Text(hidden?'••••••':metric.value==null?'—':idr(metric.value!),
          style:TextStyle(fontSize:darkHero?18:20,fontWeight:FontWeight.w700,
            color:darkHero?const Color(0xFFF2F6FF):colors.foreground))),
    ]);
  }
}
class _DashboardSurface extends StatelessWidget {
  const _DashboardSurface({required this.child,this.padding=const EdgeInsets.all(14)});
  final Widget child;
  final EdgeInsets padding;
  @override Widget build(BuildContext context){
    return GlassPanel(padding:padding,child:child);
  }
}
class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.title,{required this.action,required this.onTap});
  final String title,action;
  final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Row(children:[
    Expanded(child:Text(title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600,letterSpacing:-.25))),
    TextButton(onPressed:onTap,style:TextButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:6),
      minimumSize:const Size(44,36)),child:Text(action,style:const TextStyle(fontSize:12))),
  ]);
}
class _Shortcut extends StatelessWidget {
  const _Shortcut(this.label,this.icon,this.onTap,{this.primary=false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Expanded(child:Semantics(button:true,enabled:onTap!=null,child:PressMotion(enabled:onTap!=null,child:InkWell(
      onTap:onTap,borderRadius:BorderRadius.circular(10),child:Opacity(opacity: onTap == null ? 0.4 : 1.0,child:Padding(
        padding:const EdgeInsets.symmetric(vertical:3),child:Column(children:[
          Container(width:42,height:42,decoration:BoxDecoration(
            color:primary?c.primary:c.accent.withValues(alpha:.56),shape:BoxShape.circle),
            child:Center(child:FlowGlyph.fromMaterial(icon,size:21,color:primary?c.primaryForeground:c.primary))),
          const SizedBox(height:6),Text(label,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w500)),
        ])))))));
  }
}
class _AccountGrid extends StatelessWidget {
  const _AccountGrid({required this.wallets,required this.summary,required this.onOpen});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onOpen;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final balances=<String,double>{};
    for(final entry in summary.entries){
      balances.update(entry.wallet,(v)=>v+entry.amount,ifAbsent:()=>entry.amount);
    }
    final shown=wallets.take(6).toList();
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _PanelTitle(tr(context,'Dompet saya','My wallets'),action:tr(context,'Lihat semua','View all'),onTap:onOpen),
      if(shown.isEmpty)Padding(padding:const EdgeInsets.all(8),child:Text(tr(context,'Belum ada dompet.','No wallets yet.')))
      else LayoutBuilder(builder:(context,b){
        final columns=b.maxWidth>=450?3:2;
        final w=(b.maxWidth-8*(columns-1))/columns;
        return Wrap(spacing:8,runSpacing:8,children:[
          for(final wallet in shown) SizedBox(width:w,child:Material(color:c.muted,
            borderRadius:BorderRadius.circular(10),child:InkWell(onTap:onOpen,borderRadius:BorderRadius.circular(10),child:Padding(
              padding:const EdgeInsets.all(9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Row(children:[
                  Icon(wallet.type=='Bank'?Icons.account_balance_outlined:Icons.account_balance_wallet_outlined,size:15,color:c.primary),
                  const SizedBox(width:5),
                  Expanded(child:Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600))),
                ]),
                const SizedBox(height:6),
                FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
                  child:Text(idr(balances[wallet.name]??0),style:const TextStyle(fontSize:14,fontWeight:FontWeight.w700))),
              ]))))),
        ]);
      }),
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
