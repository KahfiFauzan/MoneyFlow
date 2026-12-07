import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/financing/domain/financing_plan.dart';
import 'package:moneyflow/shared/moneyflow_language.dart';

FinancingPlan make(InterestMethod method,{double rate=0,int? actual,int? last,int paid=0,int months=3,int service=0,bool flatOnPrice=false,InterestPeriod period=InterestPeriod.monthly}) =>
  FinancingPlan(id:'p',provider:'SPayLater',name:'Test',price:1300000,downPayment:100000,fee:0,
    months:months,rate:rate,method:method,period:period,firstDue:DateTime(2027,1,31),
    paid:paid,manualAmount:actual,manualLastAmount:last,monthlyServiceFee:service,flatOnPrice:flatOnPrice);
void main(){
  test('flat decimal, fee, DP and end-of-month schedule',(){
    final p=make(InterestMethod.flat,rate:2.95,service:10000);
    expect(p.schedule.first.amount,445400);
    expect(p.totalInterest,106200);
    expect(p.totalRepayment,1336200);
    expect(p.totalCost,1436200);
    expect(p.schedule[1].due,DateTime(2027,2,28));
    expect(identical(p.schedule,p.schedule),isTrue);
  });
  test('effective interest decreases; annual nominal and no-interest',(){
    final p=make(InterestMethod.effective,rate:12,period:InterestPeriod.yearly);
    expect(p.schedule.map((row)=>row.interest),[12000,8000,4000]);
    expect(p.totalInterest,24000);
    expect(make(InterestMethod.none,service:500).totalRepayment,1201500);
    expect(make(InterestMethod.flat,rate:1,flatOnPrice:true).schedule.first.interest,13000);
  });
  test('manual payment keeps unknown interest distinct from zero',(){
    final p=make(InterestMethod.manual,actual:450000,last:420000);
    expect(p.totalInterest,isNull);
    expect(p.remainingPrincipal,isNull);
    expect(p.totalRepayment,1320000);
    expect(FinancingPlan.fromMap('p',p.toMap()).totalInterest,isNull);
    expect(p.copyWith(paid:3).remainingPayment,0);
    expect(make(InterestMethod.none).totalInterest,0);
  });
  test('H-7 date and paid filtering',(){
    final p=make(InterestMethod.none);
    final rows=financingBetween([p],DateTime(2027,1,1),DateTime(2027,4,1));
    expect(rows.first.reminderDay,DateTime(2027,1,24));
    expect(financingBetween([p.copyWith(paid:1)],DateTime(2027,1,1),DateTime(2027,4,1)).length,2);
  });
  test('local greeting boundary and language',(){
    expect(greetingLabel(DateTime(2027,1,1,6)),'Selamat pagi');
    expect(greetingLabel(DateTime(2027,1,1,12)),'Selamat siang');
    expect(greetingLabel(DateTime(2027,1,1,16)),'Selamat sore');
    expect(greetingLabel(DateTime(2027,1,1,23),english:true),'Good evening');
  });
}
