import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../domain/financing_plan.dart';

class FinancingShortcut extends StatelessWidget {
  const FinancingShortcut({super.key, required this.plans, required this.onTap});
  final List<FinancingPlan>? plans;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final rows = plans;
    final subtitle = rows == null ? 'Buka daftar tagihan dan kalkulator bunga' :
      rows.isEmpty ? 'Mulai catat PayLater dan cicilan' :
        '${rows.where((p) => !p.complete).length} aktif · ${idr(dueWithin(rows, DateTime.now(), 7))} dalam 7 hari + lewat tempo';
    return Material(color: colors.card,borderRadius:BorderRadius.circular(13),
      child: InkWell(borderRadius:BorderRadius.circular(13),onTap:onTap,
        child: Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(
          border:Border.all(color:colors.border),borderRadius:BorderRadius.circular(13)),
          child:Row(children:[
            Container(width:40,height:40,decoration:BoxDecoration(color:colors.accent,borderRadius:BorderRadius.circular(10)),
              child:Icon(Icons.receipt_long_outlined,color:colors.primary,size:21)),
            const SizedBox(width:11),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('Tagihan & cicilan',style:TextStyle(fontWeight:FontWeight.w600,fontSize:14)),
              const SizedBox(height:4),
              Text(subtitle,maxLines:2,overflow:TextOverflow.ellipsis,
                style:TextStyle(color:colors.mutedForeground,fontSize:12)),
            ])),
            const SizedBox(width:6),
            Icon(Icons.chevron_right_rounded,color:colors.mutedForeground,size:20),
          ]))));
  }
}
