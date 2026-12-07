enum BillingCycle {
  weekly('Mingguan'),
  monthly('Bulanan'),
  yearly('Tahunan');

  const BillingCycle(this.label);
  final String label;
}

DateTime calendarDay(DateTime date) => DateTime(date.year, date.month, date.day);

String billingDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime nextBillingDate(DateTime date, BillingCycle cycle, int anchorDay) {
  if (cycle == BillingCycle.weekly) {
    return DateTime(date.year, date.month, date.day + 7);
  }
  final target = DateTime(date.year, date.month + (cycle == BillingCycle.yearly ? 12 : 1));
  final last = DateTime(target.year, target.month + 1, 0).day;
  return DateTime(target.year, target.month, anchorDay.clamp(1, last).toInt());
}

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.service,
    required this.amount,
    required this.wallet,
    required this.cycle,
    required this.due,
    required this.anchorDay,
    this.active = true,
    this.lastPaidAt,
  });

  final String id, name, service, wallet;
  final int amount, anchorDay;
  final BillingCycle cycle;
  final DateTime due;
  final bool active;
  /// Actual recorded payment timestamp, not the next scheduled due date.
  final DateTime? lastPaidAt;

  double get monthlyEquivalent => switch (cycle) {
    BillingCycle.weekly => amount * 52 / 12,
    BillingCycle.monthly => amount.toDouble(),
    BillingCycle.yearly => amount / 12,
  };

  Subscription copyWith({String? id, bool? active, DateTime? due, DateTime? lastPaidAt}) => Subscription(
    id: id ?? this.id, name: name, service: service, amount: amount,
    wallet: wallet, cycle: cycle, due: due ?? this.due, anchorDay: anchorDay,
    active: active ?? this.active, lastPaidAt:lastPaidAt??this.lastPaidAt,
  );

  void validate() {
    if (name.trim().isEmpty || name.trim().length > 80 || service.length > 40 ||
        wallet.trim().isEmpty || wallet.length > 100 ||
        amount <= 0 || amount > 999999999999 || anchorDay < 1 || anchorDay > 31 ||
        due.year < 2000 || due.year > 2100) {
      throw ArgumentError('Periksa nama, nominal, dompet dan tanggal tagihan.');
    }
  }
}

List<Subscription> orderedSubscriptions(Iterable<Subscription> rows) =>
    rows.toList()..sort((a, b) {
      if (a.active != b.active) return a.active ? -1 : 1;
      final date = a.due.compareTo(b.due);
      return date == 0 ? a.name.compareTo(b.name) : date;
    });

double monthlySubscriptionTotal(Iterable<Subscription> rows) =>
    rows.where((row) => row.active).fold<double>(0, (total, row) => total + row.monthlyEquivalent);
