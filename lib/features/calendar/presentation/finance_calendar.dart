import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../financing/domain/financing_plan.dart';
import '../../subscriptions/presentation/service_mark.dart';

class FinanceCalendar extends StatefulWidget {
  const FinanceCalendar({super.key, required this.summary, required this.subscriptions,
    required this.onRecord, required this.onRecurring, this.financing, this.onBills});
  final FinanceSummary summary;
  final List<Subscription> subscriptions;
  final ValueChanged<DateTime> onRecord;
  final VoidCallback onRecurring;
  final List<FinancingPlan>? financing;
  final VoidCallback? onBills;
  @override
  State<FinanceCalendar> createState() => _FinanceCalendarState();
}

class _FinanceCalendarState extends State<FinanceCalendar> {
  late DateTime month = DateTime(widget.summary.now.year, widget.summary.now.month);
  late DateTime selected = calendarDay(widget.summary.now);

  void move(int offset) => setState(() {
    month = DateTime(month.year, month.month + offset);
    selected = month;
  });

  @override
  Widget build(BuildContext context) {
    final first = month.weekday % 7;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final weeks = ((first + count) / 7).ceil();
    final dayRows = widget.summary.between(selected, DateTime(selected.year, selected.month, selected.day + 1));
    final bills = widget.subscriptions.where((s) => s.active && calendarDay(s.due) == selected).toList();
    final dueByDay=<DateTime,List<FinancingDue>>{};
    for(final item in financingBetween(widget.financing ?? const [],month,DateTime(month.year,month.month+1),includePaid:true)){
      (dueByDay[item.due] ??= []).add(item);
    }
    final selectedInstallments=dueByDay[selected] ?? const <FinancingDue>[];
    final colors = Theme.of(context).colorScheme;
    const navy = Color(0xFF17243A);
    return ColoredBox(color: navy, child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(padding: EdgeInsets.zero, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8), child: Row(children: [
          IconButton(onPressed: () => move(-1), color: Colors.white, tooltip: 'Bulan sebelumnya',
            icon: const Icon(Icons.chevron_left)),
          Expanded(child: Text('${monthLabel(month)} ${month.year}', textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600))),
          TextButton(onPressed: () => setState(() {
            selected = calendarDay(DateTime.now());
            month = DateTime(selected.year, selected.month);
          }), style: TextButton.styleFrom(foregroundColor: const Color(0xFFBBD5FF)), child: const Text('Hari ini')),
          IconButton(onPressed: () => move(1), color: Colors.white, tooltip: 'Bulan berikutnya',
            icon: const Icon(Icons.chevron_right)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 20), child: Column(children: [
          Row(children: [
            for (final label in ['Min','Sen','Sel','Rab','Kam','Jum','Sab'])
              Expanded(child: Center(child: Text(label, style: const TextStyle(color: Color(0xFFBAC9DE), fontSize: 11)))),
          ]),
          const SizedBox(height: 8),
          for (int week = 0; week < weeks; week++)
            Row(children: [
              for (int col = 0; col < 7; col++)
                Expanded(child: Builder(builder: (context) {
                  final d = week * 7 + col - first + 1;
                  if (d < 1 || d > count) return const SizedBox(height: 48);
                  final date = DateTime(month.year, month.month, d);
                  final transactions = widget.summary.entries.any((e) => calendarDay(e.date) == date);
                  final due = widget.subscriptions.where((e) => e.active && calendarDay(e.due) == date);
                  final chosen = date == selected;
                  return Semantics(selected: chosen, button: true, label: dateLabel(date), child: InkWell(
                    onTap: () => setState(() => selected = date), borderRadius: BorderRadius.circular(12),
                    child: Container(height: 50, margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: chosen ? const Color(0xFFBBD5FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$d', style: TextStyle(color: chosen ? navy : Colors.white,
                          fontSize: 14, fontWeight: chosen ? FontWeight.w600 : FontWeight.w400)),
                        const SizedBox(height: 4),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (transactions) Container(width: 5, height: 5,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: chosen ? navy : Colors.white70)),
                          if (transactions && due.isNotEmpty) const SizedBox(width: 3),
                          if (due.isNotEmpty) Icon(Icons.repeat, size: 12, color: chosen ? navy : const Color(0xFFBBD5FF)),
                          if (dueByDay[date]?.isNotEmpty == true) Icon(Icons.receipt_long_outlined,size:11,color:chosen?navy:const Color(0xFFBBD5FF)),
                          if (!transactions && due.isEmpty && dueByDay[date]?.isNotEmpty != true) const SizedBox(height: 12),
                        ]),
                      ]),
                    ),
                  ));
                })),
            ]),
        ])),
        Material(color: colors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: Padding(padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(
                color: colors.outline.withValues(alpha: .45), borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 18),
              Text(dateLabel(selected), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _Amount('Pemasukan', widget.summary.income(dayRows))),
                const SizedBox(width: 10),
                Expanded(child: _Amount('Pengeluaran', widget.summary.expense(dayRows))),
              ]),
              const SizedBox(height: 20),
              Text('Transaksi · ${dayRows.length}', style: const TextStyle(fontWeight: FontWeight.w600)),
              if (dayRows.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Belum ada transaksi pada tanggal ini.'))
              else TransactionList(entries: dayRows),
              const SizedBox(height: 16),
              if (bills.isNotEmpty) ...[
                const Text('Jadwal langganan', style: TextStyle(fontWeight: FontWeight.w600)),
                for (final bill in bills) ListTile(contentPadding: EdgeInsets.zero,
                  leading: ServiceMark(service: bill.service), title: Text(bill.name),
                  subtitle: Text(bill.wallet), trailing: Text(idr(bill.amount)), onTap: widget.onRecurring),
                const SizedBox(height: 12),
              ],
              if(widget.financing == null) const Text('Jadwal cicilan belum tersedia.'),
              if(selectedInstallments.isNotEmpty) ...[
                const Text('Jadwal cicilan',style:TextStyle(fontWeight:FontWeight.w600)),
                for(final item in selectedInstallments) ListTile(contentPadding:EdgeInsets.zero,
                  leading:const Icon(Icons.receipt_long_outlined),title:Text(item.plan.name),
                  subtitle:Text(item.paid?'Lunas':'Angsuran ke-${item.installment.number}'),
                  trailing:Text(idr(item.installment.amount)),onTap:widget.onBills),
              ],
              FilledButton.icon(onPressed: () => widget.onRecord(selected), icon: const Icon(Icons.add),
                label: const Text('Catat di tanggal ini'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 50), shape: const StadiumBorder())),
            ]),
          )),
      ]),
    )));
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.label, this.amount);
  final String label;
  final double amount;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(decoration: BoxDecoration(
      color: colors.surfaceContainerHighest.withValues(alpha: .65), borderRadius: BorderRadius.circular(14)),
      child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(idr(amount), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
      ])));
  }
}
