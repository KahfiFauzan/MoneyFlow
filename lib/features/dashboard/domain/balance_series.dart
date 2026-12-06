import '../../finance/domain/finance_entry.dart';

class BalancePoint {
  const BalancePoint(this.day, this.value);
  final DateTime day;
  final double value;
}

List<BalancePoint> recordedBalanceSeries(Iterable<FinanceEntry> entries, DateTime now, int days) {
  if (days < 2 || days > 366) throw ArgumentError.value(days);
  final today = DateTime(now.year, now.month, now.day);
  final first = DateTime(today.year, today.month, today.day - days + 1);
  double balance = 0;
  final daily = <DateTime, double>{};
  for (final e in entries) {
    if (e.date.isBefore(first)) {
      balance += e.amount;
      continue;
    }
    final day = DateTime(e.date.year,e.date.month,e.date.day);
    if (day.isAfter(today)) continue;
    daily.update(day,(v)=>v+e.amount,ifAbsent:()=>e.amount);
  }
  return List.generate(days,(i){
    final day = DateTime(first.year,first.month,first.day+i);
    balance += daily[day] ?? 0;
    return BalancePoint(day,balance);
  });
}
