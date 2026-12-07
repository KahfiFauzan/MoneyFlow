import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/financing/domain/financing_plan.dart';
import 'package:moneyflow/features/financing/domain/financing_insights.dart';

FinancingPlan plan({InterestMethod method=InterestMethod.flat,InterestPeriod period=InterestPeriod.monthly,
  double rate=1,int paid=0,int months=12}) => FinancingPlan(id:'gold',provider:'Cicil Emas Pegadaian',
    name:'Emas 5 gram',price:6000000,downPayment:1200000,fee:120000,months:months,
    rate:rate,period:period,method:method,firstDue:DateTime(2027,1,31),paid:paid,grams:5);

void main() {
  test('flat rate, down payment and financed fee have exact totals', () {
    final p=plan();
    expect(p.principal,4920000);
    expect(p.schedule.first.amount,459200);
    expect(p.totalInterest,590400);
    expect(p.totalRepayment,5510400);
    expect(p.remainingPrincipal,4920000);
    expect(p.schedule[1].due,DateTime(2027,2,28));
    expect(p.schedule[2].due,DateTime(2027,3,31));
    expect(p.copyWith(paid:1).remainingPayment,5051200);
    expect(p.copyWith(paid:12).next,isNull);
    expect(p.copyWith(paid:12).remainingPayment,0);
  });

  test('annuity uses remaining principal, annual rate and final rounding', () {
    final p=plan(method:InterestMethod.annuity,period:InterestPeriod.yearly,rate:12);
    expect(p.schedule.fold<int>(0,(sum,row)=>sum+row.principal!),p.principal);
    expect(p.schedule.first.interest,49200);
    expect(p.schedule.last.interest,lessThan(p.schedule.first.interest!));
    expect(p.totalInterest,lessThan(plan().totalInterest!));
    expect(p.schedule.every((row)=>row.amount>0 && row.principal!>=0),isTrue);
    expect(p.schedule.last.amount,(closeTo(p.schedule.first.amount,2)));
    expect(plan(rate:0).totalRepayment,4920000);
    expect(()=>plan(rate:1e-15,method:InterestMethod.annuity).validate(),returnsNormally);
    expect(plan(rate:1e-15,method:InterestMethod.annuity).totalInterest,0);
  });

  test('invalid inputs rejected and serialized data round trips', () {
    expect(()=>plan(rate:21).validate(),throwsArgumentError);
    expect(()=>plan(months:0).validate(),throwsArgumentError);
    expect(()=>plan(paid:13).validate(),throwsArgumentError);
    final restored=FinancingPlan.fromMap('gold',plan(paid:2).toMap());
    expect(restored.paid,2);
    expect(restored.grams,5);
    expect(restored.next!.due,DateTime(2027,3,31));
    expect(dueWithin([plan()],DateTime(2027,2,1),30),918400);
    expect(plan().overdue(DateTime(2027,2,1)),isTrue);
    expect(financingAnswer('Ringkasan cicilan saya',[plan()],DateTime(2027,2,1)),contains('Rp 918.400'));
    expect(financingAnswer('Ringkasan cicilan saya',null,DateTime(2027,2,1)),contains('belum dapat dimuat'));
  });
}
