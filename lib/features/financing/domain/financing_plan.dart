import 'dart:math' as math;
import '../../subscriptions/domain/subscription.dart';

enum InterestMethod {
  flat('Flat'), annuity('Anuitas');
  const InterestMethod(this.label);
  final String label;
}
enum InterestPeriod {
  monthly('Per bulan'), yearly('Per tahun');
  const InterestPeriod(this.label);
}

const financingProviders = [
  'SPayLater', 'GoPayLater', 'OVO PayLater', 'Kredivo', 'Akulaku', 'PayLater lainnya',
  'Cicil Emas Pegadaian', 'Cicilan lainnya',
];

class Installment {
  const Installment(this.number, this.due, this.principal, this.interest);
  final int number, principal, interest;
  final DateTime due;
  int get amount => principal + interest;
}

/// An estimate based on user-supplied contract terms, not provider quotes.
/// Fee is financed in the principal; down payment is paid upfront.
class FinancingPlan {
  const FinancingPlan({required this.id, required this.provider, required this.name,
    required this.price, required this.downPayment, required this.fee,
    required this.months, required this.rate, required this.period,
    required this.method, required this.firstDue, this.paid = 0, this.grams});
  final String id, provider, name;
  final int price, downPayment, fee, months, paid;
  final double rate;
  final double? grams;
  final InterestPeriod period;
  final InterestMethod method;
  final DateTime firstDue;

  int get principal => price - downPayment + fee;
  double get monthlyRate => rate / 100 / (period == InterestPeriod.yearly ? 12 : 1);
  bool get complete => paid >= months;

  void validate() {
    if (!financingProviders.contains(provider) || name.trim().isEmpty ||
      name.trim().length > 80 || price <= 0 || price > 999999999999 ||
      downPayment < 0 || downPayment >= price || fee < 0 ||
      fee > 999999999999 || principal > 999999999999 ||
      months < 1 || months > 120 || principal < months ||
      !rate.isFinite || rate < 0 || rate > 100 ||
      monthlyRate > .20 || paid < 0 || paid > months ||
      firstDue.year < 2000 || firstDue.year > 2100 ||
      (grams != null && (!grams!.isFinite || grams! <= 0 || grams! > 100000))) {
      throw ArgumentError('Periksa nominal, DP, biaya, tenor (1–120), bunga (maks. 20% per bulan), tanggal dan cicilan terbayar.');
    }
  }

  List<Installment> get schedule {
    validate();
    final p = principal;
    final r = monthlyRate < 1e-10 ? 0.0 : monthlyRate;
    final standard = r == 0 ? p / months :
      p * r / (1 - math.pow(1 + r, -months));
    var balance = p.toDouble();
    var previousRounded = p;
    final result = <Installment>[];
    for (var i = 0; i < months; i++) {
      final target = DateTime(firstDue.year, firstDue.month + i);
      final due = DateTime(target.year, target.month,
        math.min(firstDue.day, DateTime(target.year, target.month + 1, 0).day));
      final interest = (method == InterestMethod.flat ? p * r : balance * r).round();
      final reduction = method == InterestMethod.flat || r == 0 ? p / months :
        (standard - balance * r).clamp(0.0, balance).toDouble();
      balance = i == months - 1 ? 0.0 : math.max(0.0, balance - reduction);
      final remaining = balance.round();
      result.add(Installment(i + 1, due, previousRounded - remaining, interest));
      previousRounded = remaining;
    }
    return result;
  }

  Installment? get next => complete ? null : schedule[paid];
  int get totalInterest => schedule.fold(0, (sum, row) => sum + row.interest);
  int get totalRepayment => principal + totalInterest;
  int get remainingPrincipal => schedule.skip(paid).fold(0, (sum, row) => sum + row.principal);
  int get remainingPayment => schedule.skip(paid).fold(0, (sum, row) => sum + row.amount);
  bool overdue(DateTime now) => next != null && next!.due.isBefore(calendarDay(now));
  FinancingPlan copyWith({String? id, int? paid}) => FinancingPlan(
    id: id ?? this.id, provider: provider, name: name, price: price, downPayment: downPayment,
    fee: fee, months: months, rate: rate, period: period, method: method,
    firstDue: firstDue, paid: paid ?? this.paid, grams: grams);

  Map<String, dynamic> toMap() => {
    'provider': provider, 'name': name.trim(), 'price': price, 'downPayment': downPayment,
    'fee': fee, 'months': months, 'rate': rate, 'period': period.name, 'method': method.name,
    'firstDue': billingDateKey(firstDue), 'paid': paid, 'grams': grams,
  };

  factory FinancingPlan.fromMap(String id, Map<String, dynamic> data) {
    final row = FinancingPlan(id: id, provider: data['provider'] as String,
      name: data['name'] as String, price: (data['price'] as num).toInt(),
      downPayment: (data['downPayment'] as num).toInt(), fee: (data['fee'] as num).toInt(),
      months: (data['months'] as num).toInt(), rate: (data['rate'] as num).toDouble(),
      period: InterestPeriod.values.byName(data['period'] as String),
      method: InterestMethod.values.byName(data['method'] as String),
      firstDue: calendarDay(DateTime.parse(data['firstDue'] as String)),
      paid: (data['paid'] as num).toInt(), grams: (data['grams'] as num?)?.toDouble());
    row.validate();
    return row;
  }
}

List<FinancingPlan> orderedFinancing(Iterable<FinancingPlan> plans) => plans.toList()
  ..sort((a,b) {
    if (a.complete != b.complete) return a.complete ? 1 : -1;
    return (a.next?.due ?? a.firstDue).compareTo(b.next?.due ?? b.firstDue);
  });

int dueWithin(Iterable<FinancingPlan> plans, DateTime now, int days) {
  final end = DateTime(now.year, now.month, now.day + days);
  return plans.fold(0, (sum, plan) => sum + plan.schedule.skip(plan.paid)
    .where((row) => !row.due.isAfter(end)).fold<int>(0, (total, row) => total + row.amount));
}
