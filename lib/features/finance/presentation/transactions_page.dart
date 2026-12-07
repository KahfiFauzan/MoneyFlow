import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../core/app_theme.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../domain/finance_entry.dart';
import '../domain/finance_summary.dart';
import '../domain/transaction_filters.dart';
import 'transaction_list.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key,required this.entries,required this.onAdd,
    required this.onEdit,required this.onDelete,this.walletNames=const []});
  final List<FinanceEntry> entries;
  final List<String> walletNames;
  final VoidCallback onAdd;
  final ValueChanged<FinanceEntry> onEdit,onDelete;
  @override State<TransactionsPage> createState()=>_TransactionsPageState();
}
class _TransactionsPageState extends State<TransactionsPage>{
  final search=TextEditingController();
  EntryKind kind=EntryKind.all;
  EntryPeriod period=EntryPeriod.all;
  String? wallet;
  @override void dispose(){search.dispose();super.dispose();}
  String kindText(BuildContext c,EntryKind value)=>switch(value){
    EntryKind.all=>tr(c,'Semua','All'),
    EntryKind.income=>tr(c,'Masuk','Income'),
    EntryKind.expense=>tr(c,'Keluar','Expense'),
    EntryKind.transfer=>'Transfer',
  };
  String periodText(BuildContext c,EntryPeriod value)=>switch(value){
    EntryPeriod.all=>tr(c,'Semua tanggal','All dates'),
    EntryPeriod.currentMonth=>tr(c,'Bulan ini','This month'),
    EntryPeriod.previousMonth=>tr(c,'Bulan lalu','Last month'),
    EntryPeriod.lastSevenDays=>tr(c,'7 hari terakhir','Last 7 days'),
  };
  Future<void> filters(List<String> wallets,String? selected)async{
    var draftPeriod=period;
    String? draftWallet=selected;
    final choice=await showModalBottomSheet<({EntryPeriod period,String? wallet})>(
      context:context,isScrollControlled:true,useSafeArea:true,
      constraints:const BoxConstraints(maxWidth:480),showDragHandle:true,
      backgroundColor:ShadTheme.of(context).colorScheme.card,
      shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(26))),
      sheetAnimationStyle:sheetMotion(context),
      builder:(sheet)=>StatefulBuilder(builder:(sheet,update){
        final c=ShadTheme.of(sheet).colorScheme;
        return SafeArea(top:false,child:SingleChildScrollView(
          padding:const EdgeInsets.fromLTRB(20,0,20,20),child:Column(
            crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[
              Row(children:[
                Expanded(child:Text(tr(sheet,'Filter transaksi','Transaction filters'),style:const TextStyle(fontSize:21,fontWeight:FontWeight.w600))),
                TextButton(onPressed:()=>update((){draftPeriod=EntryPeriod.all;draftWallet=null;}),
                  child:Text(tr(sheet,'Reset','Reset'))),
              ]),
              const SizedBox(height:16),
              Text(tr(sheet,'Periode','Period'),style:TextStyle(color:c.mutedForeground,fontSize:12,fontWeight:FontWeight.w600)),
              const SizedBox(height:8),
              Wrap(spacing:8,runSpacing:6,children:[
                for(final value in EntryPeriod.values)ChoiceChip(
                  label:Text(periodText(sheet,value)),selected:value==draftPeriod,
                  onSelected:(_)=>update(()=>draftPeriod=value)),
              ]),
              const SizedBox(height:20),
              Text(tr(sheet,'Dompet','Wallet'),style:TextStyle(color:c.mutedForeground,fontSize:12,fontWeight:FontWeight.w600)),
              const SizedBox(height:8),
              Wrap(spacing:8,runSpacing:6,children:[
                ChoiceChip(label:Text(tr(sheet,'Semua dompet','All wallets')),selected:draftWallet==null,
                  onSelected:(_)=>update(()=>draftWallet=null)),
                for(final name in wallets)ChoiceChip(label:Text(name),selected:draftWallet==name,
                  onSelected:(_)=>update(()=>draftWallet=name)),
              ]),
              const SizedBox(height:24),
              FilledButton(key:const ValueKey('apply-transaction-filters'),
                style:FilledButton.styleFrom(minimumSize:const Size(0,46)),
                onPressed:()=>Navigator.pop(sheet,(period:draftPeriod,wallet:draftWallet)),
                child:Text(tr(sheet,'Terapkan filter','Apply filters'))),
            ],
          ),
        ));
      }),
    );
    if(choice==null||!mounted)return;
    setState((){period=choice.period;wallet=choice.wallet;});
  }
  @override Widget build(BuildContext context){
    final now=DateTime.now();
    final wallets={...widget.walletNames,...widget.entries.map((e)=>e.wallet)}.where((s)=>s.isNotEmpty).toList()..sort();
    final selectedWallet=wallets.contains(wallet)?wallet:null;
    final rows=TransactionFilters(query:search.text,kind:kind,period:period,wallet:selectedWallet).apply(widget.entries,now);
    final summary=FinanceSummary(rows,now:now);
    final c=ShadTheme.of(context).colorScheme;
    final filterCount=(period==EntryPeriod.all?0:1)+(selectedWallet==null?0:1);
    final changed=search.text.isNotEmpty||kind!=EntryKind.all||filterCount>0;
    final english=MoneyFlowLanguage.maybeOf(context)?.english??false;
    return LayoutBuilder(builder:(context,bounds){
      final mobile=bounds.maxWidth<600;
      return ListView(key:const ValueKey('transactions-scroll'),padding:EdgeInsets.fromLTRB(mobile?16:28,12,mobile?16:28,24),children:[
        Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:900),child:Column(
          crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
              Expanded(child:Text(tr(context,'Riwayat aktivitas','Activity history'),
                style:TextStyle(fontSize:12,color:c.mutedForeground,fontWeight:FontWeight.w500))),
              TextButton.icon(onPressed:widget.onAdd,
                icon:const Icon(CupertinoIcons.square_pencil,size:17),
                label:Text(tr(context,'Catat','Record')),style:TextButton.styleFrom(minimumSize:const Size(0,36))),
            ]),
            Container(
              padding:const EdgeInsets.fromLTRB(14,13,14,14),
              decoration:BoxDecoration(color:c.card.withValues(alpha:.92),borderRadius:BorderRadius.circular(15)),
              child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                Text(tr(context,'Arus kas terpilih','Selected cash flow'),
                  style:TextStyle(fontSize:11,color:c.mutedForeground)),
                const SizedBox(height:5),
                FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
                  child:Text(idr(summary.income(rows)-summary.expense(rows)),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w600,letterSpacing:-.7))),
                const SizedBox(height:12),
                Row(children:[
                  Expanded(child:_Total(label:tr(context,'Pemasukan','Income'),value:summary.income(rows),icon:CupertinoIcons.arrow_down_left,ink:AppTheme.incomeColor(context))),
                  Container(width:1,height:32,color:c.border,margin:const EdgeInsets.symmetric(horizontal:10)),
                  Expanded(child:_Total(label:tr(context,'Pengeluaran','Expenses'),value:summary.expense(rows),icon:CupertinoIcons.arrow_up_right,ink:AppTheme.expenseColor(context))),
                ]),
              ]),
            ),
            const SizedBox(height:14),
            Row(children:[
              Expanded(child:TextField(controller:search,key:const ValueKey('transaction-search'),
                onChanged:(_)=>setState((){}),style:const TextStyle(fontSize:13),
                decoration:InputDecoration(hintText:tr(context,'Cari transaksi','Search transactions'),
                  prefixIcon:Icon(CupertinoIcons.search,size:18,color:c.mutedForeground),
                  prefixIconConstraints:const BoxConstraints(minWidth:40,minHeight:40),
                  suffixIcon:search.text.isEmpty?null:IconButton(tooltip:tr(context,'Hapus pencarian','Clear search'),icon:const Icon(CupertinoIcons.xmark,size:15),
                    onPressed:()=>setState(()=>search.clear())),
                  isDense:true,filled:true,fillColor:c.muted,
                  contentPadding:const EdgeInsets.symmetric(vertical:11,horizontal:10),
                  border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide.none),
                  enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide.none),
                ))),
              const SizedBox(width:8),
              Material(color:filterCount>0?c.accent:c.muted,borderRadius:BorderRadius.circular(12),
                child:InkWell(key:const ValueKey('transaction-filter-button'),borderRadius:BorderRadius.circular(12),
                  onTap:()=>filters(wallets,selectedWallet),child:Padding(padding:const EdgeInsets.symmetric(horizontal:13,vertical:11),
                    child:Row(mainAxisSize:MainAxisSize.min,children:[
                      Icon(CupertinoIcons.slider_horizontal_3,size:19,color:filterCount>0?c.primary:c.foreground),
                      if(filterCount>0)...[const SizedBox(width:5),Text('$filterCount',style:TextStyle(color:c.primary,fontSize:12,fontWeight:FontWeight.w600))],
                    ])))),
            ]),
            const SizedBox(height:10),
            Container(padding:const EdgeInsets.all(3),decoration:BoxDecoration(color:c.muted,borderRadius:BorderRadius.circular(10)),
              child:Row(children:[
                for(final value in EntryKind.values)Expanded(child:Semantics(button:true,selected:kind==value,
                  child:InkWell(key:ValueKey('transaction-kind-${value.name}'),borderRadius:BorderRadius.circular(8),
                    onTap:()=>setState(()=>kind=value),child:AnimatedContainer(duration:motionDuration(context,150),
                      alignment:Alignment.center,height:33,decoration:BoxDecoration(color:kind==value?c.card:Colors.transparent,borderRadius:BorderRadius.circular(8)),
                      child:Text(kindText(context,value),maxLines:1,overflow:TextOverflow.ellipsis,
                        style:TextStyle(fontSize:12,fontWeight:kind==value?FontWeight.w600:FontWeight.w400,
                          color:kind==value?c.foreground:c.mutedForeground)))))),
              ])),
            const SizedBox(height:8),
            Row(children:[
              Expanded(child:Text('${periodText(context,period)} · ${selectedWallet??tr(context,'Semua dompet','All wallets')}',
                maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,color:c.mutedForeground))),
              if(changed)TextButton(onPressed:()=>setState((){search.clear();kind=EntryKind.all;period=EntryPeriod.all;wallet=null;}),
                style:TextButton.styleFrom(minimumSize:const Size(0,32),padding:const EdgeInsets.symmetric(horizontal:4)),
                child:Text(tr(context,'Reset','Reset'),style:const TextStyle(fontSize:11))),
            ]),
            const SizedBox(height:8),
            Row(children:[
              Expanded(child:Text(tr(context,'Aktivitas','Activity'),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w600))),
              Text(english?'${rows.length} transactions':'${rows.length} transaksi',style:TextStyle(fontSize:11,color:c.mutedForeground)),
            ]),
            TransactionList(entries:rows,groupByDate:true,onEdit:widget.onEdit,onDelete:widget.onDelete),
          ],
        ))),
      ]);
    });
  }
}
class _Total extends StatelessWidget{
  const _Total({required this.label,required this.value,required this.icon,required this.ink});
  final String label;
  final double value;
  final IconData icon;
  final Color ink;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,size:13,color:ink),const SizedBox(width:4),
        Expanded(child:Text(label,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,color:c.mutedForeground)))]),
      const SizedBox(height:5),
      FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
        child:Text(idr(value),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600))),
    ]);
  }
}
