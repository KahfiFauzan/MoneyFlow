import 'finance_entry.dart';

enum SpendingPeriod { threeDays, week, month }

class SpendingReview {
  const SpendingReview({required this.period,required this.start,required this.end,
    required this.current,required this.previous,this.budget,this.expectedBudget});
  final SpendingPeriod period;
  final DateTime start,end;
  final double current;
  final double? previous;
  final int? budget;
  final double? expectedBudget;
  double? get changePercent => previous==null||previous!<=0?null:(current/previous!-1)*100;
  bool get increased => previous!=null&&previous!>=10000&&current-previous!>=25000&&current>=previous!*1.20;
  bool get overBudget => budget!=null&&budget!>0&&current>budget!;
  bool get overPace => expectedBudget!=null&&expectedBudget!>0&&
    current-expectedBudget!>=25000&&current>=expectedBudget!*1.20;
  bool get needsAttention=>increased||overBudget||overPace;
}

/// Equal-length calendar windows including today. Transfers are excluded.
/// Previous shorter months are not compared against a longer elapsed period.
/// This is an assessment of recorded activity, not a statement about unrecorded cash.
List<SpendingReview> spendingReviews(List<FinanceEntry> entries,DateTime now,{int? monthlyBudget}){
  final end=DateTime(now.year,now.month,now.day+1);
  double total(DateTime start,DateTime stop)=>entries.where((e)=>e.isExpense&&
    e.amount.isFinite&&!e.date.isBefore(start)&&e.date.isBefore(stop))
    .fold(0.0,(sum,e)=>sum-e.amount);
  final monthStart=DateTime(now.year,now.month);
  final previousStart=DateTime(now.year,now.month-1);
  final previousDays=DateTime(now.year,now.month,0).day;
  final monthDays=DateTime(now.year,now.month+1,0).day;
  return [
    for(final item in [(SpendingPeriod.threeDays,3),(SpendingPeriod.week,7)])
      SpendingReview(period:item.$1,start:DateTime(now.year,now.month,now.day-item.$2+1),end:end,
        current:total(DateTime(now.year,now.month,now.day-item.$2+1),end),
        previous:total(DateTime(now.year,now.month,now.day-2*item.$2+1),
          DateTime(now.year,now.month,now.day-item.$2+1))),
    SpendingReview(period:SpendingPeriod.month,start:monthStart,end:end,current:total(monthStart,end),
      previous:now.day<=previousDays?total(previousStart,DateTime(previousStart.year,previousStart.month,now.day+1)):null,
      budget:monthlyBudget,expectedBudget:monthlyBudget!=null&&monthlyBudget>0?monthlyBudget*now.day/monthDays:null),
  ];
}

/// A calendar cadence avoids drift around DST or month boundaries. If review
/// dates overlap, combine them in one notification rather than sending three.
int reviewBucket(DateTime date)=>DateTime.utc(date.year,date.month,date.day)
  .difference(DateTime.utc(2020)).inDays~/3;
Map<DateTime,List<SpendingPeriod>> spendingReviewSchedule(DateTime now,{int horizonDays=30}){
  final result=<DateTime,List<SpendingPeriod>>{};
  for(var i=0;i<horizonDays;i++){
    final day=DateTime(now.year,now.month,now.day+i,19);
    if(!day.isAfter(now)){continue;}
    final days=DateTime.utc(day.year,day.month,day.day).difference(DateTime.utc(2020)).inDays;
    final kinds=[
      if(days%3==0)SpendingPeriod.threeDays,
      if(day.weekday==DateTime.sunday)SpendingPeriod.week,
      if(day.day==DateTime(day.year,day.month+1,0).day)SpendingPeriod.month,
    ];
    if(kinds.isNotEmpty){result[day]=kinds;}
  }
  return result;
}
