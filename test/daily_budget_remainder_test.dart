import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/dashboard/presentation/budget_progress.dart';

void main(){
  test('daily budget remainder uses calendar days including today',(){
    expect(daysRemainingInMonth(DateTime(2026,12,7)),25);
    expect(dailyBudgetRemainder(3000000,500000,DateTime(2026,12,7)),100000);
    expect(daysRemainingInMonth(DateTime(2028,2,28)),2);
    expect(dailyBudgetRemainder(100000,0,DateTime(2028,2,29)),100000);
    expect(dailyBudgetRemainder(100000,101000,DateTime(2026,12,7)),0);
    expect(dailyBudgetRemainder(0,0,DateTime(2026,12,7)),0);
    expect(dailyBudgetRemainder(100,0,DateTime(2026,12,29)),33);
  });
}
