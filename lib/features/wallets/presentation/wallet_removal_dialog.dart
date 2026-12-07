import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import '../domain/wallet_removal.dart';

/// The destructive-looking action removes the wallet from active lists only.
Future<bool> confirmWalletRemoval(BuildContext context,Wallet wallet,
    Future<void> Function(Wallet) onArchive) async {
  final yes=await showDialog<bool>(context:context,builder:(dialog)=>AlertDialog(
    title:Text(tr(dialog,'Arsipkan dompet?','Archive wallet?')),
    content:Text(tr(dialog,
      '${wallet.name} akan dipindahkan ke arsip. Riwayat transaksi tetap tersimpan dan dompet dapat dipulihkan.',
      '${wallet.name} will be archived. Transaction history is preserved and you can restore the wallet.')),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(dialog,false),child:Text(tr(dialog,'Batal','Cancel'))),
      TextButton(key:const ValueKey('confirm-archive-wallet'),onPressed:()=>Navigator.pop(dialog,true),
        child:Text(tr(dialog,'Arsipkan','Archive'),style:TextStyle(color:Theme.of(dialog).colorScheme.error))),
    ]));
  if(yes!=true||!context.mounted)return false;
  try{
    await onArchive(wallet);
    return true;
  }on WalletRemovalBlocked catch(e){
    if(!context.mounted)return false;
    final c=e.check;
    await showDialog<void>(context:context,builder:(dialog)=>AlertDialog(
      title:Text(tr(dialog,'Dompet belum bisa diarsipkan','Wallet cannot be archived yet')),
      content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
        if(c.balance!=0)Text(tr(dialog,
          'Saldo tercatat belum nol. Selesaikan atau pindahkan saldo terlebih dahulu.',
          'The recorded balance is not zero. Settle or transfer the balance first.')),
        if(c.linkedSubscriptions>0)...[
          const SizedBox(height:8),
          Text(tr(dialog,'Ada ${c.linkedSubscriptions} langganan terkait (termasuk yang dijeda). Pindahkan dompet pembayaran atau hapus jadwal tersebut dahulu.',
            '${c.linkedSubscriptions} linked subscriptions (including paused ones). Change their payment wallet or delete the schedule first.')),
        ],
        const SizedBox(height:12),
        Text(tr(dialog,'Tidak ada transaksi yang dihapus.','No transactions were deleted.')),
      ]),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:const Text('OK'))]));
    return false;
  }catch(_){
    if(context.mounted){
      await showDialog<void>(context:context,builder:(dialog)=>AlertDialog(
      title:Text(tr(dialog,'Dompet belum dapat diarsipkan','Unable to archive wallet')),
      content:Text(tr(dialog,'Periksa koneksi dan muat ulang daftar dompet, lalu coba lagi.','Check your connection, reload your wallets and try again.')),
      actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:const Text('OK'))]));
    }
    return false;
  }
}

/// A compact archived-wallet manager. Close after a successful restore so
/// the live parent stream or demo state can refresh the active carousel.
Future<void> showArchivedWallets(BuildContext context,List<Wallet> archived,
    FinanceSummary summary,{required Future<void> Function(Wallet) onRestore,Future<void> Function(Wallet)? onDeletePermanently,bool hidden=false}) async {
  await showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,
    showDragHandle:false,constraints:const BoxConstraints(maxWidth:440),
    backgroundColor:Colors.transparent,barrierColor:Colors.black.withValues(alpha:.48),
    sheetAnimationStyle:sheetMotion(context),
    builder:(sheet){
      bool busy=false;
      String? error;
      return StatefulBuilder(builder:(sheet,update)=>FrostedSurface(radius:20,tintOpacity:1,liquid:true,
        child:SafeArea(top:false,child:ConstrainedBox(constraints:BoxConstraints(maxHeight:MediaQuery.sizeOf(sheet).height*.76),
          child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(18,12,18,20),
            child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Center(child:Container(width:32,height:4,decoration:BoxDecoration(
                color:ShadTheme.of(sheet).colorScheme.mutedForeground.withValues(alpha:.45),borderRadius:BorderRadius.circular(3)))),
              const SizedBox(height:10),
              Row(children:[Expanded(child:Text(tr(sheet,'Arsip dompet','Archived wallets'),
                style:const TextStyle(fontSize:21,fontWeight:FontWeight.w600))),
                IconButton(onPressed:busy?null:()=>Navigator.pop(sheet),icon:const Icon(CupertinoIcons.xmark,size:18))]),
              Text(tr(sheet,'Riwayat tetap tercatat. Pulihkan dompet untuk menggunakannya kembali.',
                'History is preserved. Restore a wallet to use it again.')),
              const SizedBox(height:14),
              if(archived.isEmpty)...[
                const SizedBox(height:5),
                Icon(CupertinoIcons.archivebox,size:34,color:ShadTheme.of(sheet).colorScheme.primary),
                const SizedBox(height:12),
                Text(tr(sheet,'Belum ada dompet di arsip.','No archived wallets.'),
                  textAlign:TextAlign.center,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
                const SizedBox(height:7),
                Text(tr(sheet,'Pilih kartu aktif, lalu tekan Arsipkan kartu di bawah kartu tersebut.','Select an active card, then tap Archive card below it.'),
                  textAlign:TextAlign.center,style:TextStyle(fontSize:13,height:1.4,color:ShadTheme.of(sheet).colorScheme.mutedForeground)),
                const SizedBox(height:13),
                TextButton(key:const ValueKey('archive-empty-back'),onPressed:()=>Navigator.pop(sheet),
                  child:Text(tr(sheet,'Kembali ke dompet','Back to wallets'))),
              ],
              for(final wallet in archived)...[
                ListTile(contentPadding:EdgeInsets.zero,title:Text(wallet.name,maxLines:1,overflow:TextOverflow.ellipsis),
                  subtitle:Text(hidden?'••••••':idr(summary.walletBalance(wallet.name))),
                  trailing:TextButton(key:ValueKey('restore-wallet-${wallet.id}'),onPressed:busy?null:()async{
                    update((){busy=true;error=null;});
                    try{await onRestore(wallet);if(sheet.mounted)Navigator.pop(sheet);}
                    catch(_){if(sheet.mounted)update((){busy=false;error=tr(sheet,'Gagal memulihkan. Coba lagi.','Unable to restore. Try again.');});}
                  },child:Text(tr(sheet,'Pulihkan','Restore')))),
                if(onDeletePermanently!=null)...[
                  if(summary.entries.any((e)=>e.wallet==wallet.name))
                    Text(tr(sheet,'Riwayat transaksi ada. Dompet hanya dapat dipulihkan.','Transaction history exists. This wallet can only be restored.'),
                      style:TextStyle(fontSize:11,color:ShadTheme.of(sheet).colorScheme.mutedForeground))
                  else
                    Align(alignment:Alignment.centerLeft,child:TextButton.icon(
                      key:ValueKey('permanent-delete-wallet-${wallet.id}'),
                      onPressed:busy?null:()async{
                        final confirmed=await showDialog<bool>(context:sheet,builder:(dialog)=>AlertDialog(
                          title:Text(tr(dialog,'Hapus permanen?','Delete permanently?')),
                          content:Text(tr(dialog,'${wallet.name} akan dihapus dan tidak dapat dipulihkan. Tidak ada transaksi yang ikut dihapus.',
                            '${wallet.name} will be permanently removed and cannot be restored. No transactions will be deleted.')),
                          actions:[
                            TextButton(onPressed:()=>Navigator.pop(dialog,false),child:Text(tr(dialog,'Batal','Cancel'))),
                            TextButton(key:const ValueKey('confirm-permanent-wallet-delete'),onPressed:()=>Navigator.pop(dialog,true),
                              child:Text(tr(dialog,'Hapus permanen','Delete permanently'),style:TextStyle(color:Theme.of(dialog).colorScheme.error))),
                          ]));
                        if(confirmed!=true||!sheet.mounted)return;
                        update((){busy=true;error=null;});
                        try{await onDeletePermanently(wallet);if(sheet.mounted)Navigator.pop(sheet);}
                        on WalletRemovalBlocked catch(_){
                          if(sheet.mounted)update((){busy=false;error=tr(sheet,'Masih ada transaksi atau langganan terkait. Dompet tidak dihapus.','Transactions or linked subscriptions remain. Wallet was not deleted.');});
                        }catch(_){
                          if(sheet.mounted)update((){busy=false;error=tr(sheet,'Gagal menghapus. Periksa koneksi dan coba lagi.','Unable to delete. Check your connection and try again.');});
                        }
                      },icon:Icon(CupertinoIcons.trash,size:16,color:Theme.of(sheet).colorScheme.error),
                      label:Text(tr(sheet,'Hapus permanen','Delete permanently'),style:TextStyle(fontSize:12,color:Theme.of(sheet).colorScheme.error)))),
                ],
                const Divider(height:1),
              ],
              if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,
                style:TextStyle(color:Theme.of(sheet).colorScheme.error))),
            ]))))));
    });
}
