
import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/spending_review.dart';

FinanceEntry expense(String id,int day,double amount,{String? transfer})=>FinanceEntry(
  id:id,title:'Expense',category:'Food',wallet:'BCA',amount:-amount,date:DateTime(2026,12,day,12),transferId:transfer);
void main(){
  test('equal three-day windows exclude transfers and require a meaningful increase',(){
    final reviews=spendingReviews([
      expense('a',2,100000),expense('b',5,150000),expense('transfer',6,900000,transfer:'move'),
      expense('outside',8,500000),
    ],DateTime(2026,12,7,13));
    final r=reviews.first;
    expect(r.current,150000);expect(r.previous,100000);
    expect(r.increased,isTrue);expect(r.changePercent,50);
  });
  test('no previous transactions is not an automatic overspending alert',(){
    final r=spendingReviews([expense('a',7,500000)],DateTime(2026,12,7));
    expect(r.every((v)=>!v.needsAttention),isTrue);
  });
  test('month pace and limit use actual calendar month length',(){
    final month=spendingReviews([expense('a',7,600000)],DateTime(2026,12,7),monthlyBudget:1000000).last;
    expect(month.overPace,isTrue);expect(month.overBudget,isFalse);
    final exceeded=spendingReviews([expense('a',7,1100000)],DateTime(2026,12,7),monthlyBudget:1000000).last;
    expect(exceeded.overBudget,isTrue);
    final shorter=spendingReviews([],DateTime(2026,3,31)).last;
    expect(shorter.previous,isNull);
  });
  test('periodic review schedules combine overlaps and reserve at most 17 slots',(){
    for(var month=1;month<=12;month++){
      final now=DateTime(2026,month,1,20);
      final schedule=spendingReviewSchedule(now);
      expect(schedule.length,lessThanOrEqualTo(17));
      expect(schedule.keys.every((d)=>d.isAfter(now)&&d.hour==19),isTrue);
      expect(schedule.values.expand((v)=>v).contains(SpendingPeriod.week),isTrue);
    }
    final day=DateTime(2026,12,31,18);
    expect(spendingReviewSchedule(day)[DateTime(2026,12,31,19)],contains(SpendingPeriod.month));
    expect(reviewBucket(DateTime(2026,12,7,1)),reviewBucket(DateTime(2026,12,7,23)));
  });
}
