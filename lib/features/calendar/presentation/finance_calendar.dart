import 'package:material_ui/material_ui.dart';
import '../../../shared/moneyflow_language.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../core/app_theme.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../financing/domain/financing_plan.dart';
import '../../subscriptions/presentation/service_mark.dart';

class FinanceCalendar extends StatefulWidget {
  const FinanceCalendar({super.key,required this.summary,required this.subscriptions,
    required this.onRecord,required this.onRecurring,this.financing,this.onBills});
  final FinanceSummary summary;
  final List<Subscription> subscriptions;
  final ValueChanged<DateTime> onRecord;
  final VoidCallback onRecurring;
  final List<FinancingPlan>? financing;
  final VoidCallback? onBills;
  @override State<FinanceCalendar> createState()=>_FinanceCalendarState();
}

class _FinanceCalendarState extends State<FinanceCalendar>{
  late DateTime month=DateTime(widget.summary.now.year,widget.summary.now.month);
  late DateTime selected=calendarDay(widget.summary.now);
  void move(int offset)=>setState((){
    month=DateTime(month.year,month.month+offset);
    final last=DateTime(month.year,month.month+1,0).day;
    selected=DateTime(month.year,month.month,selected.day.clamp(1,last).toInt());
  });
  void today()=>setState((){
    selected=calendarDay(widget.summary.now);
    month=DateTime(selected.year,selected.month);
  });

  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final todayDate=calendarDay(widget.summary.now);
    final first=month.weekday%7;
    final count=DateTime(month.year,month.month+1,0).day;
    final weeks=((first+count)/7).ceil();
    final txByDay=<DateTime,List<FinanceEntry>>{};
    for(final entry in widget.summary.between(month,DateTime(month.year,month.month+1))){
      (txByDay[calendarDay(entry.date)]??=[]).add(entry);
    }
    final subsByDay=<DateTime,List<Subscription>>{};
    for(final sub in widget.subscriptions.where((s)=>s.active)){
      (subsByDay[calendarDay(sub.due)]??=[]).add(sub);
    }
    final dueByDay=<DateTime,List<FinancingDue>>{};
    for(final item in financingBetween(widget.financing??const [],month,DateTime(month.year,month.month+1),includePaid:true)){
      (dueByDay[calendarDay(item.due)]??=[]).add(item);
    }
    final dayRows=txByDay[selected]??const <FinanceEntry>[];
    final bills=subsByDay[selected]??const <Subscription>[];
    final installments=dueByDay[selected]??const <FinancingDue>[];
    Widget dot(Color color)=>Container(width:5,height:5,decoration:BoxDecoration(color:color,shape:BoxShape.circle));
    Widget legend(String label,Color color)=>Row(mainAxisSize:MainAxisSize.min,children:[
      dot(color),const SizedBox(width:5),Text(label,style:TextStyle(fontSize:11,color:c.mutedForeground)),
    ]);
    Widget calendar(bool wide)=>Material(
      key:const ValueKey('calendar-month-grid'),
      color:c.card,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12),side:BorderSide(color:c.border)),
      child:Padding(padding:EdgeInsets.all(wide?18:10),child:Column(children:[
        Row(children:[
          IconButton(tooltip:tr(context,'Bulan sebelumnya','Previous month'),onPressed:()=>move(-1),icon:const Icon(Icons.chevron_left_rounded)),
          Expanded(child:Text('${monthLabel(month,english:MoneyFlowLanguage.maybeOf(context)?.english??false)} ${month.year}',maxLines:1,overflow:TextOverflow.ellipsis,
            textAlign:TextAlign.center,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w600))),
          IconButton(tooltip:tr(context,'Bulan berikutnya','Next month'),onPressed:()=>move(1),icon:const Icon(Icons.chevron_right_rounded)),
        ]),
        Align(alignment:Alignment.centerRight,child:TextButton(onPressed:today,child:Text(tr(context,'Hari ini','Today')))),
        Row(children:[
          for(final label in (MoneyFlowLanguage.maybeOf(context)?.english==true?['Sun','Mon','Tue','Wed','Thu','Fri','Sat']:['Min','Sen','Sel','Rab','Kam','Jum','Sab']))
            Expanded(child:Center(child:Text(label,style:TextStyle(fontSize:11,color:c.mutedForeground)))),
        ]),
        const SizedBox(height:8),
        for(var week=0;week<weeks;week++)
          Row(children:[
            for(var col=0;col<7;col++)
              Expanded(child:Builder(builder:(context){
                final day=week*7+col-first+1;
                final height=wide?72.0:48.0;
                if(day<1||day>count)return SizedBox(height:height);
                final date=DateTime(month.year,month.month,day);
                final chosen=date==selected;
                final current=date==todayDate;
                final ink=chosen?c.primaryForeground:c.foreground;
                return SizedBox(height:height,child:Padding(padding:const EdgeInsets.all(2),child:Semantics(
                  label:dateLabel(date,english:MoneyFlowLanguage.maybeOf(context)?.english??false),selected:chosen,button:true,
                  child:InkWell(key:ValueKey('calendar-day-${billingDateKey(date)}'),
                    onTap:()=>setState(()=>selected=date),borderRadius:BorderRadius.circular(8),
                    child:DecoratedBox(decoration:BoxDecoration(
                      color:chosen?c.primary:Colors.transparent,borderRadius:BorderRadius.circular(8),
                      border:Border.all(color:current&&!chosen?c.primary:Colors.transparent)),
                      child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                        Text('$day',style:TextStyle(fontSize:14,fontWeight:chosen||current?FontWeight.w600:FontWeight.w400,color:ink)),
                        const SizedBox(height:5),
                        SizedBox(height:5,child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                          if(txByDay.containsKey(date))dot(chosen?ink:c.primary),
                          if(subsByDay.containsKey(date))Padding(padding:const EdgeInsets.only(left:2),child:dot(chosen?ink:AppTheme.incomeColor(context))),
                          if(dueByDay.containsKey(date))Padding(padding:const EdgeInsets.only(left:2),child:dot(chosen?ink:const Color(0xFFBA9053))),
                        ])),
                      ]),
                    ),
                  ),
                )));
              })),
          ]),
        const SizedBox(height:12),Divider(height:1,color:c.border),const SizedBox(height:10),
        Wrap(spacing:12,runSpacing:8,children:[
          legend(tr(context,'Transaksi','Transactions'),c.primary),legend(tr(context,'Langganan','Subscriptions'),AppTheme.incomeColor(context)),
          legend(tr(context,'Cicilan','Installments'),const Color(0xFFBA9053)),
        ]),
      ])),
    );
    final details=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text(dateLabel(selected,english:MoneyFlowLanguage.maybeOf(context)?.english??false),key:const ValueKey('calendar-selected-date'),
        style:const TextStyle(fontSize:21,fontWeight:FontWeight.w600)),
      const SizedBox(height:14),
      Row(children:[
        Expanded(child:_Amount(tr(context,'Pemasukan','Income'),widget.summary.income(dayRows))),
        const SizedBox(width:12),
        Expanded(child:_Amount(tr(context,'Pengeluaran','Expenses'),widget.summary.expense(dayRows))),
      ]),
      const SizedBox(height:15),
      FilledButton.icon(key:const ValueKey('calendar-record'),onPressed:()=>widget.onRecord(selected),
        icon:const Icon(Icons.add_rounded,size:19),label:Text(tr(context,'Catat di tanggal ini','Record on this date')),
        style:FilledButton.styleFrom(minimumSize:const Size(0,44),
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(8)))),
      const SizedBox(height:20),Divider(height:1,color:c.border),const SizedBox(height:13),
      Text(tr(context,'Transaksi · ${dayRows.length}','Transactions · ${dayRows.length}'),style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
      if(dayRows.isEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Text(
        tr(context,'Belum ada transaksi pada tanggal ini.','No transactions on this date.'),style:TextStyle(fontSize:13,color:c.mutedForeground)))
      else TransactionList(entries:dayRows),
      if(bills.isNotEmpty)...[
        const SizedBox(height:16),
        Text(tr(context,'Jadwal langganan','Subscription schedule'),style:TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
        for(final bill in bills)ListTile(contentPadding:EdgeInsets.zero,leading:ServiceMark(service:bill.service),
          title:Text(bill.name,maxLines:2),subtitle:Text(bill.wallet),
          trailing:Text(idr(bill.amount)),onTap:widget.onRecurring),
      ],
      if(widget.financing==null)Padding(padding:const EdgeInsets.symmetric(vertical:12),
        child:Text(tr(context,'Jadwal cicilan belum tersedia.','Installment schedule unavailable.'),style:TextStyle(color:c.mutedForeground,fontSize:12))),
      if(installments.isNotEmpty)...[
        const SizedBox(height:16),
        Text(tr(context,'Jadwal cicilan','Installment schedule'),style:TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
        for(final item in installments)ListTile(contentPadding:EdgeInsets.zero,
          leading:const Icon(Icons.receipt_long_outlined),title:Text(item.plan.name,maxLines:2),
          subtitle:Text(item.paid?tr(context,'Lunas','Paid'):tr(context,'Angsuran ke-${item.installment.number}','Payment ${item.installment.number}')),
          trailing:Text(idr(item.installment.amount)),onTap:widget.onBills),
      ],
    ]);
    return LayoutBuilder(builder:(context,b){
      final wide=b.maxWidth>=760;
      return SingleChildScrollView(key:const ValueKey('calendar-scroll'),
        padding:EdgeInsets.fromLTRB(wide?24:14,16,wide?24:14,30),
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1160),
          child:wide?Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Expanded(flex:6,child:calendar(true)),const SizedBox(width:26),Expanded(flex:4,child:details),
          ]):Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            calendar(false),const SizedBox(height:24),details,
          ]),
        )));
    });
  }
}

class _Amount extends StatelessWidget{
  const _Amount(this.label,this.amount);
  final String label;
  final double amount;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:TextStyle(fontSize:12,color:c.mutedForeground)),
      const SizedBox(height:6),
      FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
        child:Text(idr(amount),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600))),
    ]);
  }
}
