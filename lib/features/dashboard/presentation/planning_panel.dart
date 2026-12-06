import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/moneyflow_language.dart';
import '../../financing/domain/financing_plan.dart';

/// One concise planning section instead of decorative cards. Never displays
/// financial amounts when the account's balance visibility is disabled.
class PlanningPanel extends StatelessWidget {
  const PlanningPanel({super.key,required this.plans,required this.hidden,
    required this.onBills,required this.onSimulation,this.onCalendar,this.onGuide});
  final List<FinancingPlan>? plans;
  final bool hidden;
  final VoidCallback onBills,onSimulation;
  final VoidCallback? onCalendar,onGuide;

  @override Widget build(BuildContext context){
    final colors=ShadTheme.of(context).colorScheme;
    final now=DateTime.now();
    final today=DateTime(now.year,now.month,now.day);
    final limit=DateTime(now.year,now.month,now.day+8);
    final source=plans;
    final rows=hidden||source==null?<FinancingDue>[]:
      financingBetween(source,DateTime(2000),limit);
    final total=rows.fold<int>(0,(sum,row)=>sum+row.installment.amount);
    return DecoratedBox(decoration:BoxDecoration(color:colors.card,
      border:Border.all(color:colors.border),borderRadius:BorderRadius.circular(16)),
      child:Padding(padding:const EdgeInsets.all(16),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Expanded(child:Text(tr(context,'Tagihan terdekat','Upcoming bills'),
              style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700))),
            IconButton(onPressed:onBills,tooltip:tr(context,'Lihat semua tagihan','View all bills'),
              icon:const Icon(Icons.arrow_forward_rounded,size:20)),
          ]),
          Text(tr(context,'7 hari ke depan + terlambat','Next 7 days + overdue'),
            style:TextStyle(fontSize:12,color:colors.mutedForeground)),
          const SizedBox(height:6),
          if(hidden)Text('••••••••',style:const TextStyle(fontSize:25,fontWeight:FontWeight.w700))
          else if(source==null)Text(tr(context,'Data belum tersedia','Data unavailable'),style:TextStyle(color:colors.mutedForeground))
          else ...[
            Text(idr(total),style:const TextStyle(fontSize:25,fontWeight:FontWeight.w700,letterSpacing:-.5)),
            if(rows.isEmpty) Padding(padding:const EdgeInsets.symmetric(vertical:8),
              child:Text(tr(context,'Tidak ada cicilan yang perlu dibayar dalam 7 hari.','No installments due within 7 days.'),style:TextStyle(color:colors.mutedForeground,fontSize:12))),
            for(final row in rows.take(3)) ...[
              const Divider(height:16),
              InkWell(onTap:onBills,borderRadius:BorderRadius.circular(8),
                child:Row(children:[
                  Icon(row.due.isBefore(today)?Icons.error_outline:Icons.receipt_long_outlined,
                    size:20,color:row.due.isBefore(today)?colors.destructive:colors.primary),
                  const SizedBox(width:9),
                  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Text(row.plan.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600)),
                    Text(dateLabel(row.due),style:TextStyle(fontSize:11,color:colors.mutedForeground)),
                  ])),
                  Flexible(child:Text(idr(row.installment.amount),textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w600,fontSize:12))),
                ])),
            ],
          ],
          const SizedBox(height:16),
          LayoutBuilder(builder:(context,bounds){
            final add=ShadButton(expands:true,height:43,onPressed:onSimulation,
              child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                const Icon(Icons.calculate_outlined,size:18),const SizedBox(width:6),
                Flexible(child:Text(tr(context,'Simulasi cicilan','Installment calculator'),overflow:TextOverflow.ellipsis)),
              ]));
            final calendar=ShadButton.outline(expands:true,height:43,onPressed:onCalendar??onBills,
              child:Text(tr(context,'Kalender tagihan','Bill calendar'),overflow:TextOverflow.ellipsis));
            return bounds.maxWidth>=340?Row(children:[Expanded(child:add),const SizedBox(width:8),Expanded(child:calendar)]):
              Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[add,const SizedBox(height:8),calendar]);
          }),
          if(onGuide!=null) Align(alignment:Alignment.centerLeft,child:TextButton.icon(
            onPressed:onGuide,icon:const Icon(Icons.help_outline,size:17),label:Text(tr(context,'Cara menggunakan MoneyFlow','How to use MoneyFlow')))),
        ])),
    );
  }
}
