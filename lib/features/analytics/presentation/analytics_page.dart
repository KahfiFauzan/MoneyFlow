import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key, required this.summary});
  final FinanceSummary summary;
  @override
  Widget build(BuildContext context) {
    final months = summary.months;
    final incomes = months.map((m) => summary.income(summary.monthRows(m))).toList();
    final expenses = months.map((m) => summary.expense(summary.monthRows(m))).toList();
    final max = [...incomes, ...expenses].fold(1.0, math.max);
    final incoming = AppTheme.incomeColor(context), outgoing = AppTheme.expenseColor(context);
    return PageBody(children: [
      const SectionTitle('Analitik'),
      const SizedBox(height: 20),
      Text('Arus kas · 6 bulan', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      Row(children: [Icon(Icons.circle, size: 10, color: incoming), const SizedBox(width: 6), const Text('Masuk'),
        const SizedBox(width: 18), Icon(Icons.circle, size: 10, color: outgoing), const SizedBox(width: 6), const Text('Keluar')]),
      const SizedBox(height: 18),
      SizedBox(height: 155, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < months.length; i++) Expanded(child: Column(children: [
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
            _Bar(value: incomes[i], max: max, color: incoming),
            const SizedBox(width: 4), _Bar(value: expenses[i], max: max, color: outgoing),
          ])),
          const SizedBox(height: 8), Text(monthLabel(months[i])),
        ]))
      ])),
      const SizedBox(height: 28), const Divider(),
      const SectionTitle('Pengeluaran per kategori'), const SizedBox(height: 12),
      if (summary.categories.isEmpty) const EmptyState('Belum ada pengeluaran bulan ini.'),
      for (final item in summary.categories.entries) ...[
        Row(children: [Expanded(child: Text(item.key)), Text(idr(item.value))]), const SizedBox(height: 6),
        LinearProgressIndicator(value: item.value / summary.monthExpense,
          color: ShadTheme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(3)),
        const SizedBox(height: 14),
      ],
      const SizedBox(height: 20), const Divider(), const SectionTitle('Saldo akhir bulan'), const SizedBox(height: 8),
      for (final m in months) ListTile(contentPadding: EdgeInsets.zero, title: Text(monthLabel(m) + ' ' + m.year.toString()), trailing: Text(idr(summary.endBalance(m)))),
    ]);
  }
}
class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.max, required this.color});
  final double value, max;
  final Color color;
  @override
  Widget build(BuildContext context) => Tooltip(message: idr(value), child: Container(width: 12, height: 112 * value / max,
    decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(3)))));
}
