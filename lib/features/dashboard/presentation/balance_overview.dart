import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';

class BalanceOverview extends StatefulWidget {
  const BalanceOverview({super.key, required this.summary});
  final FinanceSummary summary;
  @override
  State<BalanceOverview> createState() => _BalanceOverviewState();
}
class _BalanceOverviewState extends State<BalanceOverview> {
  bool hidden = false;
  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final colors = ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text('Saldo tercatat', style: TextStyle(color: colors.mutedForeground, fontSize: 13))),
        IconButton(tooltip: hidden ? 'Tampilkan saldo' : 'Sembunyikan saldo',
          icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
          onPressed: () => setState(() => hidden = !hidden)),
      ]),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
        child: Text(hidden ? '••••••••' : idr(summary.balance),
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600, letterSpacing: -1.4))),
      const SizedBox(height: 20),
      const Divider(height: 1),
      const SizedBox(height: 16),
      Text(monthLabel(summary.now) + ' ' + summary.now.year.toString(),
        style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Metric('Pemasukan', hidden ? null : summary.monthIncome,
          AppTheme.incomeColor(context), Icons.south_west)),
        const SizedBox(width: 16),
        Expanded(child: _Metric('Pengeluaran', hidden ? null : summary.monthExpense,
          AppTheme.expenseColor(context), Icons.north_east)),
      ]),
      const SizedBox(height: 16),
      const Divider(height: 1),
      const SizedBox(height: 12),
      Row(children: [
        const Expanded(child: Text('Arus kas bersih', style: TextStyle(fontSize: 13))),
        Flexible(child: Text(hidden ? '••••••' : idr(summary.net),
          textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    ]);
  }
}
class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.color, this.icon);
  final String label;
  final double? value;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Icon(icon, color: color, size: 15), const SizedBox(width: 5),
      Flexible(child: Text(label, style: const TextStyle(fontSize: 12))),
    ]),
    const SizedBox(height: 6),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
      child: Text(value == null ? '••••••' : idr(value!),
        style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w600))),
  ]);
}
