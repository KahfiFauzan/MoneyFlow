import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';
import '../../financing/domain/financing_plan.dart';
import '../../finance/presentation/transaction_list.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key, required this.summary, this.onCalendar, this.financing});
  final VoidCallback? onCalendar;
  final FinanceSummary summary;
  final List<FinancingPlan>? financing;
  @override
  State<AnalyticsPage> createState()=>_AnalyticsPageState();
}
class _AnalyticsPageState extends State<AnalyticsPage> {
  int monthsCount=6;
  int selectedOffset=0;
  @override
  Widget build(BuildContext context) {
    final summary=widget.summary, now=widget.summary.now;
    final selected=DateTime(now.year,now.month-selectedOffset);
    final months=List.generate(monthsCount,(i)=>DateTime(now.year,now.month-monthsCount+1+i));
    final selectedRows=summary.between(selected, selectedOffset==0?summary.todayEnd:DateTime(selected.year,selected.month+1));
    final income=summary.income(selectedRows),expense=summary.expense(selectedRows);
    final categories=<String,double>{};
    for(final entry in selectedRows.where((e)=>e.isExpense)){
      categories.update(entry.category,(v)=>v-entry.amount,ifAbsent:()=>-entry.amount);
    }
    final ranked=categories.entries.toList()..sort((a,b)=>b.value.compareTo(a.value));
    final incomes=months.map((m)=>summary.income(summary.between(m,
      m.year==now.year&&m.month==now.month?summary.todayEnd:DateTime(m.year,m.month+1)))).toList();
    final expenses=months.map((m)=>summary.expense(summary.between(m,
      m.year==now.year&&m.month==now.month?summary.todayEnd:DateTime(m.year,m.month+1)))).toList();
    final maximum=[...incomes,...expenses].fold(1.0,math.max);
    final incoming=AppTheme.incomeColor(context),outgoing=AppTheme.expenseColor(context);
    final colors=ShadTheme.of(context).colorScheme;
    return PageBody(children:[
      SectionTitle('Laporan', action: widget.onCalendar == null ? null : ShadButton.outline(onPressed: widget.onCalendar,
        child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.calendar_month_outlined, size: 17), SizedBox(width: 6), Text('Kalender')]))), const SizedBox(height:18),
      Row(children:[
        Expanded(child:Text('Arus kas',style:Theme.of(context).textTheme.titleMedium)),
        for(final n in [3,6,12]) TextButton(
          style:TextButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:10),
            foregroundColor:n==monthsCount?colors.primary:colors.mutedForeground,
            backgroundColor:n==monthsCount?colors.accent:Colors.transparent),
          onPressed:()=>setState((){monthsCount=n;selectedOffset=math.min(selectedOffset,n-1);}),
          child:Text('${n}B')),
      ]),
      Row(children:[
        Icon(Icons.circle,size:9,color:incoming),const SizedBox(width:6),const Text('Pemasukan',style:TextStyle(fontSize:12)),
        const SizedBox(width:18),Icon(Icons.circle,size:9,color:outgoing),const SizedBox(width:6),const Text('Pengeluaran',style:TextStyle(fontSize:12)),
      ]),
      const SizedBox(height:16),
      SizedBox(height:155,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
        for(var i=0;i<months.length;i++) Expanded(child:InkWell(
          onTap:()=>setState(()=>selectedOffset=months.length-1-i),
          child:Container(
            decoration:BoxDecoration(color:months.length-1-i==selectedOffset?colors.accent:Colors.transparent,
              borderRadius:BorderRadius.circular(4)),
            padding:const EdgeInsets.symmetric(vertical:4),
            child:Column(children:[
              Expanded(child:Row(crossAxisAlignment:CrossAxisAlignment.end,mainAxisAlignment:MainAxisAlignment.center,children:[
                _Bar(value:incomes[i],maximum:maximum,color:incoming),
                const SizedBox(width:2),
                _Bar(value:expenses[i],maximum:maximum,color:outgoing),
              ])),
              const SizedBox(height:6),
              Text(monthLabel(months[i]),style:TextStyle(fontSize:monthsCount==12?9:11)),
            ]),
          ),
        )),
      ])),
      const SizedBox(height:6),Text('Ketuk bulan pada grafik untuk melihat rinciannya.',style:TextStyle(fontSize:11,color:colors.mutedForeground)),
      const SizedBox(height:24),const Divider(height:1),const SizedBox(height:16),
      Row(children:[
        IconButton(tooltip:'Bulan sebelumnya',onPressed:selectedOffset>=monthsCount-1?null:()=>setState(()=>selectedOffset++),icon:const Icon(Icons.chevron_left)),
        Expanded(child:Text('${monthLabel(selected)} ${selected.year}',textAlign:TextAlign.center,
          style:const TextStyle(fontWeight:FontWeight.w600))),
        IconButton(tooltip:'Bulan berikutnya',onPressed:selectedOffset==0?null:()=>setState(()=>selectedOffset--),icon:const Icon(Icons.chevron_right)),
      ]),
      for(final row in [('Pemasukan',income),('Pengeluaran',expense),('Arus kas bersih',income-expense)])
        Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(children:[
          Expanded(child:Text(row.$1)),Flexible(child:Text(idr(row.$2),textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w600))),
        ])),
      if(widget.financing != null) ...[
        const Divider(),const SectionTitle('Kewajiban cicilan'),
        Text('30 hari ke depan + lewat tempo: ${idr(dueWithin(widget.financing!,now,30))}'),
        const Text('Proyeksi pembayaran, bukan pengeluaran aktual.'),
      ],
      const SizedBox(height:20),const SectionTitle('Pengeluaran per kategori'),
      if(ranked.isEmpty)const EmptyState('Tidak ada pengeluaran pada bulan ini.'),
      for(final item in ranked) ...[
        InkWell(onTap:() async {
          await showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,
            constraints:const BoxConstraints(maxWidth:560),builder:(c)=>FractionallySizedBox(heightFactor:.80,
              child:PageBody(children:[
                SectionTitle(item.key),
                Text(idr(item.value),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w600)),
                const SizedBox(height:10),
                TransactionList(entries:selectedRows.where((e)=>e.isExpense&&e.category==item.key).toList(),groupByDate:true),
              ])));
        },child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Column(children:[
          Row(children:[
            Expanded(child:Text(item.key)),
            Text(idr(item.value),style:const TextStyle(fontWeight:FontWeight.w600)),
            const SizedBox(width:4),const Icon(Icons.chevron_right,size:18),
          ]),const SizedBox(height:8),
          LinearProgressIndicator(value:expense==0?0:item.value/expense,color:colors.primary,
            borderRadius:BorderRadius.circular(2),minHeight:5),
        ]))),
      ],
    ]);
  }
}
class _Bar extends StatelessWidget {
  const _Bar({required this.value,required this.maximum,required this.color});
  final double value,maximum;
  final Color color;
  @override
  Widget build(BuildContext context)=>Flexible(child:Tooltip(message:idr(value),
    child:Container(width:11,height:108*value/maximum,decoration:BoxDecoration(color:color,
      borderRadius:const BorderRadius.vertical(top:Radius.circular(2))))));
}
