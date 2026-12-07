import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/fintech_surface.dart';
import '../domain/card_catalog.dart';
import '../domain/wallet.dart';

/// All existing wallets, with an explicit selected state and optional ledger balance.
Future<String?> chooseWallet(BuildContext context,List<Wallet> wallets,String selectedId,
    {Map<String,double> balances=const {},bool hidden=false}) =>
  showModalBottomSheet<String>(context:context,isScrollControlled:true,
    sheetAnimationStyle:sheetMotion(context),backgroundColor:Colors.transparent,
    useSafeArea:true,showDragHandle:false,constraints:const BoxConstraints(maxWidth:520),
    builder:(context)=>FrostedSurface(radius:26,tintOpacity:.86,blurSigma:24,liquid:true,
      child:Material(type:MaterialType.transparency,child:_WalletPicker(wallets:wallets,selectedId:selectedId,balances:balances,hidden:hidden))));

class _WalletPicker extends StatefulWidget {
  const _WalletPicker({required this.wallets,required this.selectedId,required this.balances,required this.hidden});
  final List<Wallet> wallets;
  final String selectedId;
  final Map<String,double> balances;
  final bool hidden;
  @override State<_WalletPicker> createState()=>_WalletPickerState();
}
class _WalletPickerState extends State<_WalletPicker> {
  String query='';
  @override Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    final filtered=widget.wallets.where((wallet){
      final preset=CardCatalog.resolve(wallet.type,wallet.name,wallet.cardPreset);
      return '${wallet.name} ${wallet.type} ${preset.issuer} ${preset.label}'.toLowerCase().contains(query.trim().toLowerCase());
    }).toList();
    final media=MediaQuery.of(context);
    return Padding(padding:EdgeInsets.only(bottom:media.viewInsets.bottom),
      child:SafeArea(top:false,child:SizedBox(
        height:((media.size.height-media.viewInsets.bottom)*.76).clamp(180.0,600.0).toDouble(),
        child:Padding(padding:const EdgeInsets.fromLTRB(16,12,16,12),child:Column(
          crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Center(child:Container(width:34,height:4,decoration:BoxDecoration(color:colors.mutedForeground.withValues(alpha:.45),borderRadius:BorderRadius.circular(4)))),
            const SizedBox(height:8),
            Row(children:[Expanded(child:Text(tr(context,'Pilih dompet','Choose wallet'),style:const TextStyle(fontSize:23,fontWeight:FontWeight.w600))),
              IconButton(tooltip:tr(context,'Tutup','Close'),onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded,size:21))]),
            const SizedBox(height:3),
            Text('${widget.wallets.length} ${tr(context,'rekening dan dompet','accounts and wallets')}',
              style:TextStyle(fontSize:12,color:colors.mutedForeground)),
            const SizedBox(height:14),
            ShadInput(key:const ValueKey('wallet-picker-search'),placeholder:Text(tr(context,'Cari nama atau provider','Search name or provider')),
              onChanged:(value)=>setState(()=>query=value)),
            const SizedBox(height:10),
            Expanded(child:filtered.isEmpty?Center(child:Text(tr(context,'Dompet tidak ditemukan.','No wallets found.'))):
              ListView.separated(itemCount:filtered.length,separatorBuilder:(_,_)=>const Divider(height:1),
                itemBuilder:(context,i){
                  final wallet=filtered[i],selected=filtered[i].id==widget.selectedId;
                  final preset=CardCatalog.resolve(wallet.type,wallet.name,wallet.cardPreset);
                  return PressMotion(child:Material(color:selected?colors.accent:Colors.transparent,borderRadius:BorderRadius.circular(10),
                    child:ListTile(key:ValueKey('pick-wallet-${wallet.id}'),selected:selected,
                      contentPadding:const EdgeInsets.symmetric(horizontal:8,vertical:4),
                      leading:Icon(wallet.type=='Bank'?Icons.account_balance_outlined:Icons.account_balance_wallet_outlined,
                        size:22,color:colors.primary),
                      title:Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
                      subtitle:Text(selected?tr(context,'Sedang dipilih','Selected'):'${preset.label} · ${wallet.type}',
                        maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,color:colors.mutedForeground)),
                      trailing:ConstrainedBox(constraints:const BoxConstraints(maxWidth:138),child:Row(mainAxisSize:MainAxisSize.min,children:[
                        if(widget.balances.containsKey(wallet.name)||widget.balances.isNotEmpty)Flexible(child:FittedBox(fit:BoxFit.scaleDown,
                          child:Text(widget.hidden?'••••••':idr(widget.balances[wallet.name]??0),style:const TextStyle(fontWeight:FontWeight.w600,fontSize:13)))),
                        const SizedBox(width:6),
                        Icon(selected?Icons.check_circle_rounded:Icons.chevron_right_rounded,size:19,color:colors.primary),
                      ])),
                      onTap:()=>Navigator.pop(context,wallet.id))));
                })),
          ],
        )),
      )));
  }
}
