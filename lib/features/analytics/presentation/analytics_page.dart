import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../shared/moneyflow_language.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../../shared/workspace_motion.dart';
import '../../finance/domain/finance_summary.dart';
import '../../financing/domain/financing_plan.dart';
import '../../finance/presentation/transaction_list.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key, required this.summary, this.onCalendar, this.financing, this.initialWallet, this.wallets = const []});
  final VoidCallback? onCalendar;
  final FinanceSummary summary;
  final String? initialWallet;
  final List<String> wallets;
  final List<FinancingPlan>? financing;
  @override
  State<AnalyticsPage> createState()=>_AnalyticsPageState();
}
class _AnalyticsPageState extends State<AnalyticsPage> {
  int monthsCount=6;
  int selectedOffset=0;
  late String? wallet=widget.initialWallet;
  @override
  Widget build(BuildContext context) {
    final all=widget.summary, now=all.now;
    final names={...widget.wallets,...all.entries.map((e)=>e.wallet),if(widget.initialWallet!=null)widget.initialWallet!}.where((n)=>n.isNotEmpty).toList()..sort();
    final scope=names.contains(wallet)?wallet:null;
    final summary=scope==null?all:FinanceSummary(all.entries.where((e)=>e.wallet==scope),now:now);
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
      SectionTitle(tr(context,'Laporan','Reports'), action: widget.onCalendar == null ? null : ShadButton.outline(onPressed: widget.onCalendar,
        child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.calendar_month_outlined, size: 17), const SizedBox(width: 6), Text(tr(context,'Kalender','Calendar'))]))), const SizedBox(height:18),
      DropdownButtonFormField<String>(
        key:ValueKey(scope),initialValue:scope??'',isExpanded:true,
        decoration:InputDecoration(labelText:tr(context,'Dompet laporan','Report wallet'),prefixIcon:const Icon(Icons.account_balance_wallet_outlined,size:20)),
        items:[DropdownMenuItem(value:'',child:Text(tr(context,'Semua dompet','All wallets'))),
          for(final name in names)DropdownMenuItem(value:name,child:Text(name,overflow:TextOverflow.ellipsis))],
        onChanged:(v)=>setState((){wallet=v==''?null:v;selectedOffset=0;})),
      const SizedBox(height:18),
      Text(tr(context,'Arus kas','Cash flow'),style:Theme.of(context).textTheme.titleMedium),
      const SizedBox(height:8),
      Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:colors.muted,borderRadius:BorderRadius.circular(12)),
        child:Row(children:[
          for(final n in [1,3,6,12])Expanded(child:Semantics(selected:n==monthsCount,button:true,
            child:TextButton(
              style:TextButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:4,vertical:10),
                foregroundColor:n==monthsCount?colors.primary:colors.mutedForeground,
                backgroundColor:n==monthsCount?colors.card:Colors.transparent,
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(9))),
              onPressed:()=>setState((){monthsCount=n;selectedOffset=math.min(selectedOffset,n-1);}),
              child:Text(tr(context,'${n}B','${n}M'),style:TextStyle(fontWeight:n==monthsCount?FontWeight.w600:FontWeight.w400))))),
        ])),
      const SizedBox(height:14),
      Row(children:[
        Icon(Icons.circle,size:9,color:incoming),const SizedBox(width:6),Text(tr(context,'Pemasukan','Income'),style:TextStyle(fontSize:12)),
        const SizedBox(width:18),Icon(Icons.circle,size:9,color:outgoing),const SizedBox(width:6),Text(tr(context,'Pengeluaran','Expenses'),style:TextStyle(fontSize:12)),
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
              Text(monthLabel(months[i],english:MoneyFlowLanguage.maybeOf(context)?.english??false),style:TextStyle(fontSize:monthsCount==12?9:11)),
            ]),
          ),
        )),
      ])),
      const SizedBox(height:6),Text(tr(context,'Ketuk bulan pada grafik untuk melihat rinciannya.','Tap a month to see the details.'),style:TextStyle(fontSize:11,color:colors.mutedForeground)),
      const SizedBox(height:24),const Divider(height:1),const SizedBox(height:16),
      Row(children:[
        IconButton(tooltip:tr(context,'Bulan sebelumnya','Previous month'),onPressed:selectedOffset>=monthsCount-1?null:()=>setState(()=>selectedOffset++),icon:const Icon(Icons.chevron_left)),
        Expanded(child:Text('${monthLabel(selected,english:MoneyFlowLanguage.maybeOf(context)?.english??false)} ${selected.year}',textAlign:TextAlign.center,
          style:const TextStyle(fontWeight:FontWeight.w600))),
        IconButton(tooltip:tr(context,'Bulan berikutnya','Next month'),onPressed:selectedOffset==0?null:()=>setState(()=>selectedOffset--),icon:const Icon(Icons.chevron_right)),
      ]),
      for(final row in [(tr(context,'Pemasukan','Income'),income),(tr(context,'Pengeluaran','Expenses'),expense),(tr(context,'Arus kas bersih','Net cash flow'),income-expense)])
        Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(children:[
          Expanded(child:Text(row.$1)),Flexible(child:Text(idr(row.$2),textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w600))),
        ])),
      if(widget.financing != null && scope==null) ...[
        const Divider(),SectionTitle(tr(context,'Kewajiban cicilan','Installment obligations')),
        Text(tr(context,'30 hari ke depan + lewat tempo: ${idr(dueWithin(widget.financing!,now,30))}','Next 30 days + overdue: ${idr(dueWithin(widget.financing!,now,30))}')),
        Text(tr(context,'Proyeksi pembayaran, bukan pengeluaran aktual.','Projected payments, not actual expenses.')),
      ],
      const SizedBox(height:20),SectionTitle(tr(context,'Pengeluaran per kategori','Spending by category')),
      if(ranked.isEmpty)EmptyState(tr(context,'Tidak ada pengeluaran pada bulan ini.','No expenses this month.')),
      for(final item in ranked) ...[
        InkWell(onTap:() async {
          await showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,
            constraints:const BoxConstraints(maxWidth:560),builder:(c)=>FractionallySizedBox(heightFactor:.80,
              child:PageBody(children:[
                SectionTitle(categoryLabel(c,item.key)),
                Text(idr(item.value),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w600)),
                const SizedBox(height:10),
                TransactionList(entries:selectedRows.where((e)=>e.isExpense&&e.category==item.key).toList(),groupByDate:true),
              ])));
        },child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Column(children:[
          Row(children:[
            Expanded(child:Text(categoryLabel(context,item.key))),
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
    child:AnimatedContainer(duration:motionDuration(context,260),curve:Curves.easeOutCubic,width:11,height:108*value/maximum,decoration:BoxDecoration(color:color,
      borderRadius:const BorderRadius.vertical(top:Radius.circular(2))))));
}
