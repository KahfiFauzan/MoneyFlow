import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/subscriptions/domain/subscription.dart';

Subscription row(String id, int amount, BillingCycle cycle, {bool active = true}) => Subscription(
  id: id, name: id, service: 'custom', wallet: 'BCA', amount: amount,
  cycle: cycle, due: DateTime(2027, 1, 31), anchorDay: 31, active: active);

void main() {
  test('month-end billing keeps the original anchor day', () {
    final first = nextBillingDate(DateTime(2027, 1, 31), BillingCycle.monthly, 31);
    expect(first, DateTime(2027, 2, 28));
    expect(nextBillingDate(first, BillingCycle.monthly, 31), DateTime(2027, 3, 31));
  });
  test('annual leap-day billing recovers the original date', () {
    expect(nextBillingDate(DateTime(2028, 2, 29), BillingCycle.yearly, 29), DateTime(2029, 2, 28));
    expect(nextBillingDate(DateTime(2031, 2, 28), BillingCycle.yearly, 29), DateTime(2032, 2, 29));
  });
  test('weekly billing advances seven calendar days', () {
    expect(nextBillingDate(DateTime(2026, 12, 29), BillingCycle.weekly, 29), DateTime(2027, 1, 5));
  });
  test('monthly equivalent excludes paused services', () {
    expect(monthlySubscriptionTotal([
      row('monthly', 60000, BillingCycle.monthly),
      row('yearly', 120000, BillingCycle.yearly),
      row('weekly', 12000, BillingCycle.weekly),
      row('paused', 999000, BillingCycle.monthly, active: false),
    ]), 122000);
  });
  test('recorded payment timestamp survives pausing and resuming',(){
    final paid=DateTime(2026,12,7,15,30);
    final subscription=row('paid',50000,BillingCycle.monthly).copyWith(lastPaidAt:paid);
    expect(subscription.copyWith(active:false).lastPaidAt,paid);
    expect(subscription.copyWith(due:DateTime(2027,2,28)).lastPaidAt,paid);
  });
  test('invalid amounts cannot be stored', () {
    expect(() => row('bad', 0, BillingCycle.monthly).validate(), throwsArgumentError);
  });
}
