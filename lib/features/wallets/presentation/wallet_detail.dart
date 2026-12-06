import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';

Future<void> openWalletDetail(BuildContext context,Wallet wallet,FinanceSummary summary,
    {VoidCallback? onStyle}) async {
  final result=await Navigator.of(context).push<String>(MaterialPageRoute(builder:(routeContext)=>Scaffold(
    appBar:AppBar(title:Text(wallet.name)),
    body:PageBody(children:[
      if(wallet.type=='Bank') ...[
        Align(alignment:Alignment.centerLeft,child:BankCardPreview(name:wallet.name,
          preset:CardCatalog.byId(wallet.cardPreset),style:wallet.cardStyle??'Blue',
          balance:summary.walletBalance(wallet.name))),
        if(onStyle!=null) Align(alignment:Alignment.centerLeft,child:ShadButton.ghost(
          onPressed:()=>Navigator.pop(routeContext, 'style'),child:const Text('Ubah desain kartu'))),
      ] else ...[
        Text('Saldo tercatat · ${wallet.type}',style:Theme.of(context).textTheme.bodySmall),
        const SizedBox(height:8),
        Text(idr(summary.walletBalance(wallet.name)),style:const TextStyle(fontSize:30,fontWeight:FontWeight.w600)),
      ],
      const SizedBox(height:20), const Divider(),
      const SectionTitle('Riwayat dompet'),
      TransactionList(entries:summary.sorted.where((e)=>e.wallet==wallet.name).toList(),groupByDate:true),
    ]),
  )));
  if(result=='style'&&context.mounted)onStyle?.call();
}
