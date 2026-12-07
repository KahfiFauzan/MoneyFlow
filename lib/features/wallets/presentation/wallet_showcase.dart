import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/horizontal_drag_region.dart';
import '../../../shared/brand_logo.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';
import 'wallet_activity_panel.dart';
import 'wallet_picker.dart';

/// Wallet workspace v4. One selected account and one activity view.
/// Narrow screens scroll normally; wide screens show a searchable account
/// list beside the selected account. The narrow card supports horizontal swipes.
class WalletShowcase extends StatefulWidget {
  const WalletShowcase({super.key, required this.wallets, required this.summary,
    required this.onAdd, required this.onRecord, required this.onTransfer,
    required this.onRecurring, required this.onAnalytics, required this.onDetail,
    this.onStyle, this.onEdit, this.onDelete, this.extra, this.accountName,this.onRecurringFor, this.onAnalyticsFor, this.showPickerOnStart=false});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onAdd, onRecurring, onAnalytics;
  final ValueChanged<Wallet> onRecord, onDetail;
  final ValueChanged<Wallet>? onTransfer, onStyle, onRecurringFor, onAnalyticsFor;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget? extra;
  final String? accountName;
  final bool showPickerOnStart;

  @override
  State<WalletShowcase> createState() => _WalletShowcaseState();
}

class _WalletShowcaseState extends State<WalletShowcase> {
  String? selectedId;
  bool hidden=false;
  String query='';
  double swipeDistance=0;

  void moveCard(int delta) {
    final index=widget.wallets.indexWhere((w)=>w.id==selected?.id);
    final next=index+delta;
    if(index>=0 && next>=0 && next<widget.wallets.length) select(widget.wallets[next]);
  }
  final desktopScroll=ScrollController();

  Wallet? get selected {
    for(final wallet in widget.wallets) {
      if(wallet.id==selectedId){return wallet;}
    }
    return widget.wallets.isEmpty?null:widget.wallets.first;
  }

  void select(Wallet wallet) {
    if(selected?.id==wallet.id)return;
    setState(()=>selectedId=wallet.id);
    if(desktopScroll.hasClients){
      final duration=motionDuration(context,240);
      if(duration==Duration.zero){desktopScroll.jumpTo(0);}
      else{desktopScroll.animateTo(0,duration:duration,curve:Curves.easeOutCubic);}
    }
  }

  Future<void> pick() async {
    final balances=<String,double>{for(final wallet in widget.wallets)wallet.name:0};
    for(final entry in widget.summary.entries){balances.update(entry.wallet,(v)=>v+entry.amount,ifAbsent:()=>entry.amount);}
    final id=await chooseWallet(context,widget.wallets,selected?.id??'',balances:balances,hidden:hidden);
    if(!mounted||id==null){return;}
    for(final wallet in widget.wallets) {
      if(wallet.id==id){select(wallet);break;}
    }
  }

  @override void initState(){
    super.initState();
    if(widget.showPickerOnStart){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted){pick();}});}
  }
  @override void dispose(){desktopScroll.dispose();super.dispose();}

  Widget card(Wallet wallet,{bool compact=false}) {
    final preset=CardCatalog.resolve(wallet.type,wallet.name,wallet.cardPreset);
    return BankCardPreview(name:wallet.name,type:wallet.type,preset:preset,
      style:CardCatalog.resolveStyle(preset,wallet.cardPreset,wallet.cardStyle),
      compactFace:compact,hideBalance:hidden,accountName:widget.accountName,
      balance:widget.summary.walletBalance(wallet.name),animatedLight:!compact);
  }

  IconData iconFor(Wallet wallet)=>switch(wallet.type){
    'Bank'=>Icons.account_balance_outlined,
    'Tunai'=>Icons.payments_outlined,
    'E-money'=>Icons.credit_card_outlined,
    _=>Icons.account_balance_wallet_outlined,
  };

  @override
  Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    final active=selected;
    final balances=<String,double>{};
    // A single pass: selecting or listing accounts does not rescan the ledger
    // for each wallet. The selected transaction list alone is sorted.
    final rows=<FinanceEntry>[];
    for(final entry in widget.summary.entries){
      balances.update(entry.wallet,(v)=>v+entry.amount,ifAbsent:()=>entry.amount);
      if(entry.wallet==active?.name){rows.add(entry);}
    }
    rows.sort((a,b)=>b.date.compareTo(a.date));
    final total=widget.summary.balance;
    return LayoutBuilder(builder:(context,bounds){
      final wide=bounds.maxWidth>=820;
      final header=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        if(wide)...[
        Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            if(wide)...[
              Text(tr(context,'Dompet & rekening','Wallets & accounts'),
                style:const TextStyle(fontSize:27,fontWeight:FontWeight.w600,letterSpacing:-.65)),
              const SizedBox(height:4),
            ],
            Text('${widget.wallets.length} ${tr(context,'dompet tercatat','recorded wallets')}',
              style:TextStyle(color:colors.mutedForeground,fontSize:12)),
          ])),
          const SizedBox(width:8),
          ShadButton(height:40,onPressed:widget.onAdd,
            leading:const Icon(CupertinoIcons.plus,size:17),
            child:Text(tr(context,'Tambah','Add'))),
        ]),
        const SizedBox(height:9),
        ],
        Material(type:MaterialType.transparency,child:Padding(padding:const EdgeInsets.symmetric(vertical:8,horizontal:3),child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            if(!wide) ...[
              Text(tr(context,'Dompet saya','My wallets'),style:const TextStyle(fontSize:25,fontWeight:FontWeight.w600,letterSpacing:-.45)),
              const SizedBox(height:6),
              Text(tr(context,'Total saldo tercatat','Total recorded balance'),style:TextStyle(color:colors.mutedForeground,fontSize:11)),
              const SizedBox(height:3),
            ] else ...[
              Text(tr(context,'Total saldo tercatat','Total recorded balance'),
                style:TextStyle(color:colors.mutedForeground,fontSize:12)),
              const SizedBox(height:5),
            ],
            FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
              child:Text(hidden?'••••••••':idr(total),
                style:TextStyle(fontSize:wide?30:17,fontWeight:FontWeight.w600,letterSpacing:-.35))),
          ])),
          IconButton(tooltip:hidden?'Tampilkan nominal':'Sembunyikan nominal',
            onPressed:()=>setState(()=>hidden=!hidden),
            icon:Icon(hidden?CupertinoIcons.eye_slash:CupertinoIcons.eye,color:colors.mutedForeground,size:21)),
          if(!wide) Tooltip(message:tr(context,'Tambah dompet','Add wallet'),child:ShadButton.ghost(
            width:44,height:44,padding:EdgeInsets.zero,onPressed:widget.onAdd,
            child:const Icon(CupertinoIcons.plus,size:25))),
        ]))),
      ]);
      Widget title()=>Row(children:[
        Expanded(child:Text(tr(context,'Kartu saya','My cards'),
          style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700))),
        TextButton(onPressed:widget.wallets.isEmpty?null:pick,
          child:Row(mainAxisSize:MainAxisSize.min,children:[Text(tr(context,'Daftar dompet','All wallets')),const SizedBox(width:4),const Icon(CupertinoIcons.chevron_right,size:17)])),
      ]);
      Widget cardStrip()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        title(),
        SizedBox(height:103,child:HorizontalDragRegion(child:ListView.separated(
          scrollDirection:Axis.horizontal,itemCount:widget.wallets.length,
          separatorBuilder:(_,_)=>const SizedBox(width:8),
          itemBuilder:(context,i){
            final wallet=widget.wallets[i];
            final chosen=wallet.id==active?.id;
            return Semantics(selected:chosen,button:true,label:wallet.name,child:Material(
              type:MaterialType.transparency,child:InkWell(
                key:ValueKey('mobile-wallet-${wallet.id}'),onTap:()=>select(wallet),
                borderRadius:BorderRadius.circular(12),child:SizedBox(width:115,child:Column(
                  crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                    AnimatedContainer(duration:motionDuration(context,180),padding:const EdgeInsets.all(3),
                      decoration:BoxDecoration(borderRadius:BorderRadius.circular(12),
                        border:Border.all(color:chosen?colors.primary:colors.border,width:chosen?2:1)),
                      child:Stack(children:[
                        card(wallet,compact:true),
                        if(chosen)Positioned(top:3,right:3,child:Container(width:18,height:18,
                          decoration:BoxDecoration(color:colors.primary,shape:BoxShape.circle),
                          child:Icon(CupertinoIcons.checkmark,size:12,color:colors.primaryForeground))),
                      ])),
                    const SizedBox(height:5),
                    Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
                      style:TextStyle(fontSize:11,fontWeight:chosen?FontWeight.w600:FontWeight.w400,
                        color:chosen?colors.primary:colors.foreground)),
                  ],
                )),
              ),
            ));
          },
        ))),
      ]);
      Widget mainCard(Widget child)=>wide?_WalletSurface(child:child):child;
      final detail=active==null?Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        _WalletSurface(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Icon(CupertinoIcons.rectangle_stack,size:28,color:colors.primary),
          const SizedBox(height:12),
          Text(tr(context,'Tambahkan dompet pertama','Add your first wallet'),
            style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600)),
          const SizedBox(height:6),
          Text(tr(context,'Catat rekening bank, uang tunai atau e-wallet untuk mulai mengelola transaksi.','Add a bank account, cash or e-wallet to start tracking transactions.'),
            style:TextStyle(color:colors.mutedForeground,fontSize:13,height:1.45)),
          const SizedBox(height:12),
          ShadButton(onPressed:widget.onAdd,child:Text(tr(context,'Tambah dompet','Add wallet'))),
        ])),
        if(widget.extra!=null&&!hidden)...[const SizedBox(height:16),widget.extra!],
      ]):Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        mainCard(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(wide) Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(active.name,maxLines:1,overflow:TextOverflow.ellipsis,
                style:const TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
              Text(tr(context,'Rekening dipilih','Selected account'),style:TextStyle(color:colors.mutedForeground,fontSize:12)),
            ])),
            if(widget.onStyle!=null) IconButton(
              tooltip:tr(context,'Ubah desain kartu','Edit card design'),
              onPressed:()=>widget.onStyle!(active),icon:const Icon(CupertinoIcons.paintbrush,size:20)),
          ]),
          if(wide)const SizedBox(height:14),
          LayoutBuilder(builder:(context,c){
            final face=PressMotion(enabled:!hidden,depth:.018,child:InkWell(key:ValueKey('wallet-card-${active.id}'),
              onTap:hidden?null:()=>widget.onDetail(active),
              borderRadius:BorderRadius.circular(16),child:EntranceMotion(key:ValueKey(active.id),child:card(active,compact:wide))));
            final preview=wide ? face : GestureDetector(
              key: const ValueKey('wallet-swipe-area'),
              onHorizontalDragStart: (_)=>setState(()=>swipeDistance=0),
              onHorizontalDragUpdate: (d)=>setState(()=>swipeDistance+=d.delta.dx),
              onHorizontalDragEnd: (d){
                final v=d.primaryVelocity??0;
                final distance=swipeDistance;
                setState(()=>swipeDistance=0);
                if(distance.abs()>36 || v.abs()>250) {
                  moveCard((distance.abs()>36?distance:v)<0?1:-1);
                }
              },
              onHorizontalDragCancel: ()=>setState(()=>swipeDistance=0),
              child:TweenAnimationBuilder<double>(
                tween:Tween<double>(end:(swipeDistance*.22).clamp(-24.0,24.0).toDouble()),
                duration:motionDuration(context,swipeDistance==0?220:0),
                curve:Curves.easeOutCubic,child:face,
                builder:(context,x,child)=>Transform.translate(offset:Offset(x,0),transformHitTests:false,child:child)));
            final stacked=!wide||c.maxWidth<260;
            final money=Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(tr(context,'Saldo tersedia (catatan)','Recorded balance'),
                style:TextStyle(color:colors.mutedForeground,fontSize:11)),
              const SizedBox(height:5),
              FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
                child:Text(hidden?'••••••':idr(balances[active.name]??0),
                  style:TextStyle(fontSize:wide?26:21,fontWeight:FontWeight.w700,letterSpacing:-.55))),
              if(!stacked&&!hidden)TextButton(onPressed:()=>widget.onDetail(active),
                style:TextButton.styleFrom(padding:EdgeInsets.zero,alignment:Alignment.centerLeft),
                child:Text(tr(context,'Detail rekening','Account details'))),
            ]);
            if(stacked){return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:380),child:preview)),
              if(!wide && widget.wallets.length>1) Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                IconButton(tooltip:tr(context,'Kartu sebelumnya','Previous card'),
                  onPressed:widget.wallets.first.id==active.id?null:()=>moveCard(-1),
                  icon:const Icon(CupertinoIcons.chevron_left,size:21)),
                Text('${widget.wallets.indexWhere((w)=>w.id==active.id)+1} / ${widget.wallets.length}',
                  style:TextStyle(fontSize:12,color:colors.mutedForeground)),
                IconButton(tooltip:tr(context,'Kartu berikutnya','Next card'),
                  onPressed:widget.wallets.last.id==active.id?null:()=>moveCard(1),
                  icon:const Icon(CupertinoIcons.chevron_right,size:21)),
              ]),
              if(wide)Row(children:[Expanded(child:money),
                if(!hidden)TextButton(onPressed:()=>widget.onDetail(active),child:Text(tr(context,'Detail','Details'))),
              ]),
            ]);}
            return Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
              Expanded(flex:5,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:310),child:preview))),
              const SizedBox(width:14),Expanded(flex:5,child:money),
            ]);
          }),
          if(wide)...[const SizedBox(height:16),Row(children:[
            WalletQuickAction(tr(context,'Catat','Record'),Icons.edit_note_rounded,()=>widget.onRecord(active),primary:true),
            WalletQuickAction(tr(context,'Transfer','Transfer'),Icons.swap_horiz,
              widget.onTransfer==null?null:()=>widget.onTransfer!(active)),
            WalletQuickAction(tr(context,'Langganan','Recurring'),Icons.repeat_rounded,
              widget.onRecurringFor==null?widget.onRecurring:()=>widget.onRecurringFor!(active)),
            WalletQuickAction(tr(context,'Laporan','Reports'),Icons.pie_chart_outline,
              widget.onAnalyticsFor==null?widget.onAnalytics:()=>widget.onAnalyticsFor!(active)),
          ])],
        ])),
        if(!wide)...[
          const SizedBox(height:12),
          Builder(builder:(context){
            final actions=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Row(children:[
                Expanded(child:Text(active.name,maxLines:1,overflow:TextOverflow.ellipsis,
                  style:const TextStyle(fontSize:20,fontWeight:FontWeight.w600))),
                if(widget.onStyle!=null)IconButton(tooltip:tr(context,'Ubah desain kartu','Edit card design'),
                  onPressed:()=>widget.onStyle!(active),icon:const Icon(CupertinoIcons.paintbrush,size:20)),
                if(!hidden)TextButton(onPressed:()=>widget.onDetail(active),child:Text(tr(context,'Detail','Details'))),
              ]),
              const SizedBox(height:10),
              Row(children:[
            WalletQuickAction(tr(context,'Catat','Record'),Icons.edit_note_rounded,()=>widget.onRecord(active),primary:true),
            WalletQuickAction(tr(context,'Transfer','Transfer'),Icons.swap_horiz,
              widget.onTransfer==null?null:()=>widget.onTransfer!(active)),
            WalletQuickAction(tr(context,'Langganan','Recurring'),Icons.repeat_rounded,
              widget.onRecurringFor==null?widget.onRecurring:()=>widget.onRecurringFor!(active)),
            WalletQuickAction(tr(context,'Laporan','Reports'),Icons.pie_chart_outline,
              widget.onAnalyticsFor==null?widget.onAnalytics:()=>widget.onAnalyticsFor!(active)),
          ]),
            ]);
            return Theme.of(context).brightness==Brightness.dark
              ?GlassHero(radius:23,padding:const EdgeInsets.fromLTRB(12,7,12,16),child:actions)
              :_WalletSurface(child:actions);
          }),
        ],
        if(!wide)...[const SizedBox(height:12),cardStrip()],
        const SizedBox(height:14),
        _WalletSurface(child:WalletActivityPanel(controller:desktopScroll,embedded:true,
          title:tr(context,'Aktivitas ${active.name}','${active.name} activity'),
          rows:rows,hidden:hidden,
          monthIncome:widget.summary.income(rows.where((e)=>!e.date.isBefore(widget.summary.monthStart)&&e.date.isBefore(widget.summary.todayEnd))),
          monthExpense:widget.summary.expense(rows.where((e)=>!e.date.isBefore(widget.summary.monthStart)&&e.date.isBefore(widget.summary.todayEnd))),
          actions:const [],showFlow:wide,onExpand:null,previewLimit:wide?8:3,
          onDetail:hidden?null:()=>widget.onDetail(active),onEdit:widget.onEdit,onDelete:widget.onDelete)),
        if(!hidden&&widget.extra!=null)...[const SizedBox(height:14),_WalletSurface(child:widget.extra!)],
      ]);
      if(wide){
        final filtered=widget.wallets.where((w)=>'${w.name} ${w.type}'.toLowerCase().contains(query.trim().toLowerCase())).toList();
        return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1340),
          child:Padding(padding:const EdgeInsets.fromLTRB(24,18,24,16),child:Column(
            crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              header,const SizedBox(height:20),
              Expanded(child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                SizedBox(width:bounds.maxWidth>=1150?310:250,child:_WalletSurface(child:Column(
                  crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                    title(),
                    ShadInput(placeholder:Text(tr(context,'Cari rekening','Search accounts')),
                      onChanged:(value)=>setState(()=>query=value)),
                    const SizedBox(height:10),
                    Expanded(child:filtered.isEmpty?Center(child:Text(tr(context,'Tidak ada rekening','No accounts'))):
                      ListView.separated(itemCount:filtered.length,separatorBuilder:(_,_)=>const SizedBox(height:5),
                        itemBuilder:(context,i){
                          final wallet=filtered[i];
                          final isSelected=wallet.id==active?.id;
                          return AnimatedContainer(duration:motionDuration(context,220),curve:Curves.easeOutCubic,
                            decoration:BoxDecoration(color:isSelected?colors.accent:Colors.transparent,borderRadius:BorderRadius.circular(10)),
                            child:PressMotion(child:Material(type:MaterialType.transparency,child:ListTile(
                              key:ValueKey('desktop-wallet-${wallet.id}'),selected:isSelected,
                              contentPadding:const EdgeInsets.symmetric(horizontal:10,vertical:3),
                              leading:BrandLogo.wallet(preset:CardCatalog.resolve(wallet.type,wallet.name,wallet.cardPreset),label:wallet.name,width:42,height:32,fallbackIcon:iconFor(wallet)),
                              title:Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis,
                                style:const TextStyle(fontWeight:FontWeight.w600,fontSize:13)),
                              subtitle:Text(hidden?'••••••':idr(balances[wallet.name]??0),maxLines:1,overflow:TextOverflow.ellipsis),
                              trailing:Icon(isSelected?CupertinoIcons.checkmark_circle:CupertinoIcons.chevron_right,size:18,color:colors.mutedForeground),
                              onTap:()=>select(wallet)))));
                        })),
                  ]))),
                const SizedBox(width:18),
                Expanded(child:SingleChildScrollView(controller:desktopScroll,child:detail)),
              ])),
            ],
          )),
        ));
      }
      return ListView(key:const ValueKey('wallet-workspace-v4'),padding:const EdgeInsets.fromLTRB(16,12,16,24),children:[
        header,const SizedBox(height:12),
        detail,
      ]);
    });
  }
}

class _WalletSurface extends StatelessWidget {
  const _WalletSurface({required this.child});
  final Widget child;
  @override Widget build(BuildContext context){
    return GlassPanel(padding:const EdgeInsets.all(14),child:child);
  }
}
