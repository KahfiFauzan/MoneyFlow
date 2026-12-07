import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/fintech_surface.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../subscriptions/presentation/service_mark.dart';
import '../domain/financing_plan.dart';

/// A distinct bill calendar/list, not a second copy of the dashboard.
/// Changes to payment records remain in their original feature pages.
class BillSchedulePage extends StatefulWidget {
  const BillSchedulePage({super.key,required this.subscriptions,required this.plans,required this.now,
    required this.onSubscriptions,required this.onInstallments,required this.onCalendar});
  final List<Subscription>? subscriptions;
  final List<FinancingPlan>? plans;
  final DateTime now;
  final VoidCallback onSubscriptions,onInstallments,onCalendar;
  @override State<BillSchedulePage> createState()=>_BillSchedulePageState();
}

typedef _Bill = ({String name,String detail,DateTime due,int amount,String? service,bool installment});

class _BillSchedulePageState extends State<BillSchedulePage>{
  int days=30;
  int kind=0;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final today=calendarDay(widget.now);
    final end=DateTime(today.year,today.month,today.day+days+1);
    final bills=<_Bill>[
      for(final row in widget.subscriptions??const <Subscription>[])
        if(row.active&&calendarDay(row.due).isBefore(end))
          (name:row.name,detail:row.wallet,due:calendarDay(row.due),amount:row.amount,service:row.service,installment:false),
      for(final row in financingBetween(widget.plans??const <FinancingPlan>[],DateTime(2000),end))
        (name:row.plan.name,detail:'${row.plan.provider} · Angsuran ${row.installment.number}',
          due:calendarDay(row.due),amount:row.installment.amount,service:null,installment:true),
    ]..sort((a,b)=>a.due.compareTo(b.due));
    final visible=bills.where((b)=>kind==0||(kind==1&&!b.installment)||(kind==2&&b.installment)).toList();
    final total=visible.fold<int>(0,(sum,b)=>sum+b.amount);
    final incomplete=widget.plans==null||widget.subscriptions==null;
    Widget group(String title,List<_Bill> rows)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Padding(padding:const EdgeInsets.only(top:18,bottom:8),child:Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600))),
      for(final b in rows)...[
        Material(color:c.card.withValues(alpha:.88),child:ListTile(
          contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:4),
          leading:b.service==null?Icon(Icons.credit_card_outlined,color:c.primary):ServiceMark(service:b.service!),
          title:Text(b.name,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w500)),
          subtitle:Text('${dateLabel(b.due)} · ${b.detail}',maxLines:2,overflow:TextOverflow.ellipsis,
            style:TextStyle(fontSize:11,color:b.due.isBefore(today)?c.destructive:c.mutedForeground)),
          trailing:ConstrainedBox(constraints:const BoxConstraints(maxWidth:115),child:FittedBox(fit:BoxFit.scaleDown,
            child:Text(idr(b.amount),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600)))),
          onTap:b.installment?widget.onInstallments:widget.onSubscriptions,
        )),
        Divider(height:1,color:c.border),
      ],
    ]);
    return ListView(key:const ValueKey('bill-schedule-page'),padding:const EdgeInsets.fromLTRB(16,14,16,28),children:[
      Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:Column(
        crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          FrostedSurface(radius:16,tintOpacity:.88,blurSigma:12,liquid:true,padding:const EdgeInsets.all(16),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('Tagihan dalam $days hari + terlambat',style:TextStyle(fontSize:13,color:c.mutedForeground)),
              const SizedBox(height:6),
              FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
                child:Text(incomplete?'Data belum lengkap':idr(total),style:const TextStyle(fontSize:29,fontWeight:FontWeight.w600))),
              const SizedBox(height:6),
              Text('${visible.length} jadwal tercatat',style:TextStyle(fontSize:12,color:c.mutedForeground)),
            ])),
          const SizedBox(height:15),
          Row(children:[
            Expanded(child:OutlinedButton.icon(onPressed:widget.onSubscriptions,icon:const Icon(Icons.repeat_rounded,size:17),label:const Text('Langganan'))),
            const SizedBox(width:8),
            Expanded(child:OutlinedButton.icon(onPressed:widget.onInstallments,icon:const Icon(Icons.credit_card_outlined,size:17),label:const Text('Cicilan'))),
          ]),
          TextButton.icon(onPressed:widget.onCalendar,icon:const Icon(Icons.calendar_month_outlined,size:17),label:const Text('Kalender pembayaran')),
          Wrap(spacing:7,children:[for(final n in [7,30,90])ChoiceChip(label:Text('$n hari'),selected:days==n,onSelected:(_)=>setState(()=>days=n))]),
          const SizedBox(height:7),
          Wrap(spacing:7,children:[for(final (id,label) in [(0,'Semua'),(1,'Langganan'),(2,'Cicilan')])
            ChoiceChip(label:Text(label),selected:kind==id,onSelected:(_)=>setState(()=>kind=id))]),
          if(visible.any((b)=>b.due.isBefore(today)))group('Terlambat',visible.where((b)=>b.due.isBefore(today)).toList()),
          if(visible.any((b)=>!b.due.isBefore(today)))group('Jatuh tempo berikutnya',visible.where((b)=>!b.due.isBefore(today)).toList()),
          if(visible.isEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:28),child:Text(
            incomplete?'Jadwal belum tersedia.':'Tidak ada tagihan pada periode ini.',textAlign:TextAlign.center,style:TextStyle(color:c.mutedForeground))),
          const SizedBox(height:14),
          Text('Pilih tagihan untuk membuka pengelolaan langganan atau cicilan. Tidak ada pembayaran bank otomatis.',
            style:TextStyle(fontSize:12,color:c.mutedForeground,height:1.4)),
        ],
      ))),
    ]);
  }
}
