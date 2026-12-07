import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import '../../../shared/moneyflow_language.dart';
import '../../../core/formatters.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/horizontal_drag_region.dart';
import '../../../shared/workspace_motion.dart';
import '../../wallets/domain/card_catalog.dart';
import '../../wallets/domain/wallet.dart';
import '../../wallets/presentation/bank_card_preview.dart';

/// The same saved card artwork used by the home and wallet pages. Horizontal
/// touch/mouse scrolling reveals accounts; selection requires an explicit tap.
class WalletCardSelector extends StatefulWidget {
  const WalletCardSelector({super.key,required this.label,required this.names,required this.wallets,
    required this.selected,required this.onSelect,required this.keyPrefix,this.enabled=true,this.balances});
  final String label,keyPrefix;
  final List<String> names;
  final List<Wallet> wallets;
  final String? selected;
  final ValueChanged<String> onSelect;
  final bool enabled;
  final Map<String,double>? balances;
  @override State<WalletCardSelector> createState()=>_WalletCardSelectorState();
}
class _WalletCardSelectorState extends State<WalletCardSelector>{
  final scroll=ScrollController();
  static const width=124.0;
  static const spacing=8.0;
  Wallet account(String name){
    for(final wallet in widget.wallets){if(wallet.name==name)return wallet;}
    final lower=name.trim().toLowerCase();
    final p=CardCatalog.presets.where((p)=>p.issuer.toLowerCase()==lower||p.id==lower).firstOrNull;
    return Wallet(id:name,name:name,type:p?.walletType??'Lainnya',cardPreset:p?.id);
  }
  @override void initState(){super.initState();reveal();}
  @override void didUpdateWidget(covariant WalletCardSelector oldWidget){
    super.didUpdateWidget(oldWidget);
    if(oldWidget.selected!=widget.selected)reveal();
  }
  void reveal(){WidgetsBinding.instance.addPostFrameCallback((_){
    if(!mounted||!scroll.hasClients)return;
    final i=widget.names.indexOf(widget.selected??'');
    if(i<0)return;
    final start=i*(width+spacing);
    final end=start+width;
    final current=scroll.offset;
    final viewport=scroll.position.viewportDimension;
    final desired=(start<current?start:end>current+viewport?end-viewport:current)
      .clamp(0.0,scroll.position.maxScrollExtent).toDouble();
    if((desired-current).abs()<1)return;
    final duration=motionDuration(context,180);
    if(duration==Duration.zero){scroll.jumpTo(desired);}else{
      scroll.animateTo(desired,duration:duration,curve:Curves.easeOutCubic);
    }
  });}
  @override void dispose(){scroll.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(widget.label.isNotEmpty)...[
        Row(children:[
          Expanded(child:Text(widget.label,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600))),
          if(widget.selected!=null&&widget.selected!.isNotEmpty)Flexible(child:Text(widget.selected!,
            maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.end,style:TextStyle(fontSize:11,color:c.primary))),
        ]),const SizedBox(height:6),
      ],
      if(widget.names.isEmpty)
        Text(tr(context,'Tidak ada dompet tersedia.','No wallets available.'),style:TextStyle(fontSize:12,color:c.mutedForeground))
      else HorizontalDragRegion(child:SingleChildScrollView(
        key:ValueKey('${widget.keyPrefix}-carousel'),controller:scroll,scrollDirection:Axis.horizontal,
        child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          for(final name in widget.names)Padding(padding:const EdgeInsets.only(right:spacing),
            child:Builder(builder:(context){
              final w=account(name);
              final p=CardCatalog.resolve(w.type,w.name,w.cardPreset);
              final selected=widget.selected==name;
              return SizedBox(width:width,child:Semantics(button:true,selected:selected,label:'Pilih $name',
                child:Material(type:MaterialType.transparency,child:InkWell(
                  key:ValueKey('${widget.keyPrefix}-$name'),borderRadius:BorderRadius.circular(13),
                  onTap:widget.enabled?(){HapticFeedback.selectionClick();widget.onSelect(name);}:null,
                  child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                    AnimatedContainer(duration:motionDuration(context,180),
                      padding:const EdgeInsets.all(3),
                      decoration:BoxDecoration(borderRadius:BorderRadius.circular(13),
                        color:selected?c.primary.withValues(alpha:.15):Colors.transparent,
                        border:Border.all(color:selected?c.primary:c.border,width:selected?2:1)),
                      child:Stack(children:[
                        BankCardPreview(name:w.name,type:w.type,preset:p,
                          style:CardCatalog.resolveStyle(p,w.cardPreset,w.cardStyle),compactFace:true),
                        if(selected)Positioned(top:3,right:3,child:Container(width:20,height:20,
                          decoration:BoxDecoration(color:c.primary,shape:BoxShape.circle,
                            border:Border.all(color:c.primaryForeground.withValues(alpha:.55))),
                          child:Icon(CupertinoIcons.checkmark,size:14,color:c.primaryForeground))),
                      ])),
                    const SizedBox(height:5),
                    Text(name,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
                      style:TextStyle(fontSize:11,fontWeight:selected?FontWeight.w600:FontWeight.w400,
                        color:selected?c.primary:c.foreground)),
                    if(widget.balances!=null)...[
                      const SizedBox(height:3),
                      FittedBox(fit:BoxFit.scaleDown,child:Text(
                        idr(widget.balances![name]??0),key:ValueKey('${widget.keyPrefix}-balance-$name'),
                        style:TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:selected?c.primary:c.foreground))),
                    ],
                  ]),
                )),
              ));
            })),
        ]),
      )),
      if(widget.names.length>2)Padding(padding:const EdgeInsets.only(top:4),
        child:Text(tr(context,'Geser kartu untuk melihat lainnya','Swipe cards to see more'),style:TextStyle(fontSize:10,color:c.mutedForeground))),
    ]);
  }
}
