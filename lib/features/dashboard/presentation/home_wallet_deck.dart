import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../../finance/domain/finance_summary.dart';
import '../../wallets/domain/wallet.dart';
import '../../wallets/domain/card_catalog.dart';
import '../../wallets/presentation/bank_card_preview.dart';

/// Uses saved wallet artwork, rather than generic balance tiles.
/// All pointer types can drag the selected card; arrows and tap remain usable.
class HomeWalletDeck extends StatefulWidget {
  const HomeWalletDeck({super.key,required this.wallets,required this.summary,
    required this.onOpenAll,required this.onOpen,this.accountName,this.compact=false,
    this.singleHero=false,this.hidden=false,this.onTogglePrivacy});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onOpenAll;
  final ValueChanged<Wallet> onOpen;
  final String? accountName;
  final bool compact,singleHero,hidden;
  final VoidCallback? onTogglePrivacy;
  @override State<HomeWalletDeck> createState()=>_HomeWalletDeckState();
}

class _HomeWalletDeckState extends State<HomeWalletDeck>{
  String? selectedId;
  double drag=0;
  int get index {
    final found=widget.wallets.indexWhere((wallet)=>wallet.id==selectedId);
    return found<0?0:found;
  }
  void move(int delta){
    final next=index+delta;
    if(next<0||next>=widget.wallets.length)return;
    setState(()=>selectedId=widget.wallets[next].id);
  }
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Expanded(child:Text(widget.singleHero?tr(context,'Dompet utama','Main wallet'):tr(context,'Dompet saya','My wallets'),style:const TextStyle(fontSize:19,fontWeight:FontWeight.w600))),
        if(widget.singleHero)IconButton(key:const ValueKey('dashboard-balance-privacy'),
          tooltip:widget.hidden?tr(context,'Tampilkan nominal ringkasan','Show amounts'):tr(context,'Sembunyikan nominal ringkasan','Hide amounts'),
          onPressed:widget.onTogglePrivacy,icon:Icon(widget.hidden?CupertinoIcons.eye_slash:CupertinoIcons.eye,size:21,color:c.mutedForeground)),
        TextButton(onPressed:widget.onOpenAll,child:Row(mainAxisSize:MainAxisSize.min,children:[Text(tr(context,'Lihat semua','View all')),const SizedBox(width:4),const Icon(CupertinoIcons.chevron_right,size:14)])),
      ]),
      if(widget.wallets.isEmpty)
        Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Text(
          tr(context,'Belum ada dompet.','No wallets yet.'),style:TextStyle(color:c.mutedForeground)))
      else ...[
        LayoutBuilder(builder:(context,bounds){
          // Keep the real card aspect ratio; use the available phone width.
          final width=(bounds.maxWidth-4).clamp(0.0,widget.singleHero?340.0:widget.compact?380.0:340.0).toDouble();
          final wallet=widget.wallets[index];
          final preset=CardCatalog.resolve(wallet.type,wallet.name,wallet.cardPreset);
          return GestureDetector(
            key:const ValueKey('home-wallet-swipe'),
            behavior:HitTestBehavior.opaque,
            onHorizontalDragStart:(_)=>setState(()=>drag=0),
            onHorizontalDragUpdate:(event)=>setState(()=>drag+=event.delta.dx),
            onHorizontalDragCancel:()=>setState(()=>drag=0),
            onHorizontalDragEnd:(event){
              final velocity=event.primaryVelocity??0;
              final direction=drag.abs()>=36?drag:velocity.abs()>=250?velocity:0;
              setState(()=>drag=0);
              if(direction!=0)move(direction<0?1:-1);
            },
            child:Padding(
              padding:EdgeInsets.symmetric(vertical:widget.compact?0:5),
              child:Center(child:Transform.translate(
                offset:Offset((drag*.15).clamp(-14.0,14.0).toDouble(),0),
                child:AnimatedSwitcher(
                  duration:motionDuration(context,240),
                  switchInCurve:Curves.easeOutCubic,switchOutCurve:Curves.easeInCubic,
                  transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,
                    child:ScaleTransition(scale:Tween<double>(begin:.97,end:1).animate(animation),child:child)),
                  child:SizedBox(
                    key:ValueKey('home-wallet-art-${wallet.id}'),
                    width:width,height:width*202/320,
                    child:Semantics(button:!widget.hidden,label:tr(context,'Buka dompet ${wallet.name}','Open wallet ${wallet.name}'),
                      child:Material(type:MaterialType.transparency,child:InkWell(
                        key:ValueKey('home-wallet-open-${wallet.id}'),
                        borderRadius:BorderRadius.circular(16),onTap:widget.hidden?null:()=>widget.onOpen(wallet),
                        child:BankCardPreview(name:wallet.name,type:wallet.type,preset:preset,
                          style:CardCatalog.resolveStyle(preset,wallet.cardPreset,wallet.cardStyle),
                          balance:widget.summary.walletBalance(wallet.name),hideBalance:widget.hidden,accountName:widget.accountName,animatedLight:true),
                      )),
                    ),
                  ),
                ),
              )),
            ),
          );
        }),
        if(widget.wallets.length==1)Padding(padding:const EdgeInsets.only(top:6),child:Text(widget.wallets.single.name,
          key:const ValueKey('home-single-wallet-name'),maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
          style:TextStyle(fontSize:13,color:c.mutedForeground,fontWeight:FontWeight.w600)))else Row(children:[
          IconButton(tooltip:tr(context,'Dompet sebelumnya','Previous wallet'),
            onPressed:index>0?()=>move(-1):null,icon:const Icon(CupertinoIcons.chevron_left)),
          Expanded(child:Column(children:[
            Text(widget.wallets[index].name,maxLines:1,overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
            Text('${index+1} / ${widget.wallets.length}',key:const ValueKey('home-wallet-position'),
              style:TextStyle(color:c.mutedForeground,fontSize:11)),
          ])),
          IconButton(tooltip:tr(context,'Dompet berikutnya','Next wallet'),
            onPressed:index+1<widget.wallets.length?()=>move(1):null,icon:const Icon(CupertinoIcons.chevron_right)),
        ]),
        if(widget.wallets.length>1&&!widget.compact)Text(tr(context,'Geser kartu atau gunakan panah','Swipe the card or use the arrows'),
          textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:c.mutedForeground)),
      ],
    ]);
  }
}
