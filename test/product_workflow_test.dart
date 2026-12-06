import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/transaction_filters.dart';
import 'package:moneyflow/features/dashboard/domain/balance_series.dart';

FinanceEntry entry(String id,double amount,DateTime date,{String wallet='BCA',String? transferId}) =>
  FinanceEntry(id:id,title:id,amount:amount,category:'Makanan',wallet:wallet,date:date,transferId:transferId);

void main(){
  final now=DateTime(2026,12,6);
  final rows=[
    entry('Gaji',100000,DateTime(2026,11,29)),
    entry('Kopi',-5000,DateTime(2026,12,1,9)),
    entry('Makan',-10000,DateTime(2026,12,1,12)),
    entry('Transfer',-20000,DateTime(2026,12,2),transferId:'t'),
    entry('Transfer masuk',20000,DateTime(2026,12,2),wallet:'Tunai',transferId:'t'),
    entry('Mendatang',-9000,DateTime(2026,12,7)),
  ];
  test('filters by period, kind, wallet and query',(){
    final result=const TransactionFilters(query:'kopi',kind:EntryKind.expense,period:EntryPeriod.currentMonth,wallet:'BCA').apply(rows,now);
    expect(result.map((e)=>e.title),['Kopi']);
    expect(const TransactionFilters(kind:EntryKind.expense,period:EntryPeriod.currentMonth).apply(rows,now).length,2);
    expect(const TransactionFilters(kind:EntryKind.transfer,period:EntryPeriod.currentMonth).apply(rows,now).length,2);
  });
  test('groups same calendar day in descending order',(){
    final groups=groupEntriesByDay(rows);
    expect(groups[DateTime(2026,12,1)]!.map((e)=>e.title),['Makan','Kopi']);
    expect(groups.keys.first,DateTime(2026,12,7));
  });
  test('balance trend includes opening balance and excludes future entries',(){
    final points=recordedBalanceSeries(rows,now,7);
    expect(points.length,7);
    expect(points.first.value,100000);
    expect(points.last.value,85000);
    expect(points.last.day,now);
  });
}
