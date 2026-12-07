import 'dart:math' as math;
import '../../subscriptions/domain/subscription.dart';

enum InterestMethod {
  flat('Flat'), annuity('Anuitas'), effective('Efektif'), none('Tanpa bunga'), manual('Nominal manual');
  const InterestMethod(this.label);
  final String label;
}
enum InterestPeriod {
  monthly('Per bulan'), yearly('Per tahun');
  const InterestPeriod(this.label);
  final String label;
}

const financingProviders = [
  'SPayLater', 'GoPayLater', 'OVO PayLater', 'Kredivo', 'Akulaku', 'PayLater lainnya',
  'Cicil Emas Pegadaian', 'Cicilan lainnya', 'Kendaraan', 'Elektronik', 'Pinjaman pribadi', 'Custom',
];

class Installment {
  const Installment(this.number, this.due, this.principal, this.interest,
      {this.serviceFee = 0, this.manualAmount});
  final int number, serviceFee;
  final int? principal, interest, manualAmount;
  final DateTime due;
  int get amount => manualAmount ?? (principal! + interest! + serviceFee);
}

/// An estimate based on user-supplied contract terms, not provider quotes.
/// Fee is financed in the principal; down payment is paid upfront.
class FinancingPlan {
  FinancingPlan({required this.id, required this.provider, required this.name,
    required this.price, required this.downPayment, required this.fee,
    required this.months, required this.rate, required this.period,
    required this.method, required this.firstDue, this.paid = 0, this.grams, this.upfrontFee = 0, this.monthlyServiceFee = 0,
    this.flatOnPrice = false, this.manualAmount, this.manualLastAmount, this.legacySchedule = false});
  final String id, provider, name;
  final int price, downPayment, fee, months, paid, upfrontFee, monthlyServiceFee;
  final int? manualAmount, manualLastAmount;
  final bool flatOnPrice, legacySchedule;
  bool get isManual => method == InterestMethod.manual;
  final double rate;
  final double? grams;
  final InterestPeriod period;
  final InterestMethod method;
  final DateTime firstDue;

  int get principal => price - downPayment + fee;
  double get monthlyRate => isManual || method == InterestMethod.none ? 0 : rate / 100 / (period == InterestPeriod.yearly ? 12 : 1);
  bool get complete => paid >= months;

  void validate() {
    if (!financingProviders.contains(provider) || name.trim().isEmpty ||
      name.trim().length > 80 || price <= 0 || price > 999999999999 ||
      downPayment < 0 || downPayment >= price || fee < 0 ||
      fee > 999999999999 || principal > 999999999999 ||
      months < 1 || months > 120 || (!isManual && principal < months) ||
      upfrontFee < 0 || upfrontFee > 999999999999 ||
      monthlyServiceFee < 0 || monthlyServiceFee > 999999999999 ||
      !rate.isFinite || rate < 0 || rate > 240 ||
      (!legacySchedule && ((rate * 100).roundToDouble() - rate * 100).abs() > 1e-7) ||
      monthlyRate > .20 || paid < 0 || paid > months ||
      ((isManual || method == InterestMethod.none) && rate != 0) ||
      (flatOnPrice && method != InterestMethod.flat) ||
      (isManual && (manualAmount == null || manualAmount! <= 0 || manualAmount! > 999999999999 || monthlyServiceFee != 0)) ||
      (!isManual && manualAmount != null) ||
      (manualLastAmount != null && (!isManual || manualLastAmount! <= 0 || manualLastAmount! > 999999999999)) ||
      firstDue.year < 2000 || firstDue.year > 2100 ||
      (grams != null && (!grams!.isFinite || grams! <= 0 || grams! > 100000))) {
      throw ArgumentError('Periksa nominal, DP, biaya, tenor (1–120), bunga (maks. 20% per bulan), tanggal dan cicilan terbayar.');
    }
  }

  // Cache immutable schedules: dashboard, reports and calendar reuse the same math.
  late final List<Installment> schedule = _buildSchedule();

  static int _roundRatio(int a, int b, int denominator) {
    final n = BigInt.from(a) * BigInt.from(b);
    final d = BigInt.from(denominator);
    return ((n * BigInt.two + d) ~/ (d * BigInt.two)).toInt();
  }

  List<Installment> _buildSchedule() {
    validate();
    if (legacySchedule) return _legacySchedule();
    final p = principal;
    final basisPoints = (rate * 100).round();
    final r = basisPoints == 0 ? 0.0 : monthlyRate;
    final denominator = 10000 * (period == InterestPeriod.yearly ? 12 : 1);
    final standard = r == 0 ? p / months : p * r / (1 - math.pow(1 + r, -months));
    var balance = p;
    final result = <Installment>[];
    for (var i = 0; i < months; i++) {
      final target = DateTime(firstDue.year, firstDue.month + i);
      final due = DateTime(target.year, target.month,
        math.min(firstDue.day, DateTime(target.year, target.month + 1, 0).day));
      if (isManual) {
        result.add(Installment(i + 1, due, null, null,
          manualAmount: i == months - 1 ? manualLastAmount ?? manualAmount! : manualAmount!));
        continue;
      }
      final interestBase = method == InterestMethod.flat ? (flatOnPrice ? price : p) : balance;
      final interest = method == InterestMethod.none ? 0 : _roundRatio(interestBase, basisPoints, denominator);
      final equalPrincipal = p - _roundRatio(p, months - i - 1, months);
      final reduction = i == months - 1 ? balance :
        method == InterestMethod.annuity && r != 0
          ? (standard.round() - interest).clamp(0, balance).toInt()
          : (equalPrincipal - (p - balance)).clamp(0, balance).toInt();
      balance -= reduction;
      result.add(Installment(i + 1, due, reduction, interest, serviceFee: monthlyServiceFee));
    }
    return List.unmodifiable(result);
  }

  // Keep existing saved v1 contracts stable, including their original rounding.
  List<Installment> _legacySchedule() {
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
    return List.unmodifiable(result);
  }

  Installment? get next => complete ? null : schedule[paid];
  int? get totalInterest => isManual ? null : schedule.fold<int>(0, (sum, row) => sum + row.interest!);
  int get totalRepayment => schedule.fold<int>(0, (sum,row) => sum + row.amount);
  int get totalCost => totalRepayment + downPayment + upfrontFee;
  int? get remainingPrincipal => isManual ? null : schedule.skip(paid).fold<int>(0, (sum, row) => sum + row.principal!);
  int get remainingPayment => schedule.skip(paid).fold(0, (sum, row) => sum + row.amount);
  bool overdue(DateTime now) => next != null && next!.due.isBefore(calendarDay(now));
  FinancingPlan copyWith({String? id, int? paid}) => FinancingPlan(
    id: id ?? this.id, provider: provider, name: name, price: price, downPayment: downPayment,
    fee: fee, months: months, rate: rate, period: period, method: method,
    firstDue: firstDue, paid: paid ?? this.paid, grams: grams, upfrontFee: upfrontFee, monthlyServiceFee: monthlyServiceFee,
    flatOnPrice: flatOnPrice, manualAmount: manualAmount, manualLastAmount: manualLastAmount, legacySchedule: legacySchedule);

  Map<String, dynamic> toMap() => {
    'provider': provider, 'name': name.trim(), 'price': price, 'downPayment': downPayment,
    'fee': fee, 'months': months, 'rate': isManual ? null : rate, 'period': period.name, 'method': method.name,
    'firstDue': billingDateKey(firstDue), 'paid': paid, 'grams': grams,
    'upfrontFee': upfrontFee, 'monthlyServiceFee': monthlyServiceFee, 'flatOnPrice': flatOnPrice,
    'manualAmount': manualAmount, 'manualLastAmount': manualLastAmount, 'calculationVersion': legacySchedule ? 1 : 2,
  };

  factory FinancingPlan.fromMap(String id, Map<String, dynamic> data) {
    final row = FinancingPlan(id: id, provider: data['provider'] as String,
      name: data['name'] as String, price: (data['price'] as num).toInt(),
      downPayment: (data['downPayment'] as num).toInt(), fee: (data['fee'] as num).toInt(),
      months: (data['months'] as num).toInt(), rate: (data['rate'] as num?)?.toDouble() ?? 0,
      period: InterestPeriod.values.byName(data['period'] as String),
      method: InterestMethod.values.byName(data['method'] as String),
      firstDue: calendarDay(DateTime.parse(data['firstDue'] as String)),
      paid: (data['paid'] as num).toInt(), grams: (data['grams'] as num?)?.toDouble(),
      upfrontFee: (data['upfrontFee'] as num?)?.toInt() ?? 0,
      monthlyServiceFee: (data['monthlyServiceFee'] as num?)?.toInt() ?? 0,
      flatOnPrice: data['flatOnPrice'] == true,
      manualAmount: (data['manualAmount'] as num?)?.toInt(),
      manualLastAmount: (data['manualLastAmount'] as num?)?.toInt(),
      legacySchedule: data['calculationVersion'] == null || data['calculationVersion'] == 1);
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

class FinancingDue {
  const FinancingDue(this.plan, this.installment);
  final FinancingPlan plan;
  final Installment installment;
  DateTime get due => installment.due;
  DateTime get reminderDay => DateTime(due.year,due.month,due.day-7);
  bool get paid => installment.number <= plan.paid;
}
List<FinancingDue> financingBetween(Iterable<FinancingPlan> plans, DateTime start, DateTime end,
    {bool includePaid = false}) => [
  for (final plan in plans)
    for (final row in plan.schedule.skip(includePaid ? 0 : plan.paid))
      if (!row.due.isBefore(start) && row.due.isBefore(end)) FinancingDue(plan,row),
]..sort((a,b) => a.due.compareTo(b.due));
