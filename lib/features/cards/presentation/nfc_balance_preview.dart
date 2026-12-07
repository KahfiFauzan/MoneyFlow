import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../../shared/moneyflow_language.dart';

/// Pure result presentation: rendering a reading never persists anything.
class NfcBalancePreview extends StatelessWidget {
  const NfcBalancePreview({super.key,required this.issuer,required this.balance,this.previousBalance});
  final String issuer;
  final int balance;
  final int? previousBalance;
  @override
  Widget build(BuildContext context) {
    final delta=previousBalance==null ? null : balance-previousBalance!;
    return Surface(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Icon(Icons.check_circle_outline,color:Theme.of(context).colorScheme.primary,size:20),
        const SizedBox(width:8),Expanded(child:Text(issuer,style:const TextStyle(fontWeight:FontWeight.w600))),
      ]),
      const SizedBox(height:12),
      Text(tr(context,'Saldo terbaru dari kartu','Latest card balance')),
      const SizedBox(height:4),
      Text(idr(balance),style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w700)),
      const Divider(height:24),
      _BalanceRow(label:tr(context,'Saldo tercatat sebelumnya','Previous recorded balance'),
        value:previousBalance==null ? tr(context,'Belum diketahui','Unknown') : idr(previousBalance!)),
      const SizedBox(height:8),
      _BalanceRow(label:tr(context,'Selisih saldo','Balance difference'),
        value:delta==null ? '—' : delta>0 ? '+${idr(delta)}' : idr(delta)),
      const SizedBox(height:12),
      Text(tr(context,'Pembacaan eksperimental. Bandingkan dengan aplikasi penerbit. Selisih tidak otomatis menjadi transaksi.','Experimental reading. Compare with the issuer app. The difference is not automatically a transaction.'),
        style:Theme.of(context).textTheme.bodySmall),
    ]));
  }
}
class _BalanceRow extends StatelessWidget {
  const _BalanceRow({required this.label,required this.value});
  final String label,value;
  @override
  Widget build(BuildContext context)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:Text(label,style:Theme.of(context).textTheme.bodySmall)),
    const SizedBox(width:12),
    Flexible(child:Text(value,textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w600))),
  ]);
}
