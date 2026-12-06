import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/moneyflow_language.dart';
import '../../finance/domain/finance_summary.dart';

class BalanceOverview extends StatelessWidget {
  const BalanceOverview({super.key, required this.summary, required this.hidden, required this.onToggle});
  final FinanceSummary summary;
  final bool hidden;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFFF5F7FC);
    const muted = Color(0xFFB9C8DC);
    return DecoratedBox(decoration:BoxDecoration(
      color:const Color(0xFF172A49),
      border:Border.all(color:const Color(0xFF30496E)),
      borderRadius:BorderRadius.circular(18)),
      child:Padding(padding:const EdgeInsets.fromLTRB(20,12,20,18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(tr(context,'Total saldo tercatat','Recorded balance'), style: const TextStyle(color: muted, fontSize: 13))),
            IconButton(tooltip: hidden ? 'Tampilkan nominal ringkasan' : 'Sembunyikan nominal ringkasan',
              color: muted, onPressed: onToggle,
              icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 21)),
          ]),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(hidden ? '••••••••' : idr(summary.balance), style: const TextStyle(
              color: ink, fontSize: 36, fontWeight: FontWeight.w600, letterSpacing: -.8,
              fontFeatures: [ui.FontFeature.tabularFigures()]))),
          const SizedBox(height: 16),
          Text('${monthLabel(summary.now)} ${summary.now.year}', style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _Metric(tr(context,'Pemasukan','Income'), hidden ? null : summary.monthIncome,
              const Color(0xFFBBD5FF), Icons.south_west_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _Metric(tr(context,'Pengeluaran','Expenses'), hidden ? null : summary.monthExpense,
              const Color(0xFFF3B7B1), Icons.north_east_rounded)),
          ]),
          const SizedBox(height: 18),
          const Divider(color: Color(0xFF3A4C68), height: 1),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(tr(context,'Arus kas bersih','Net cash flow'), style: const TextStyle(fontSize: 12, color: muted))),
            Flexible(child: Text(hidden ? '••••••' : idr(summary.net), textAlign: TextAlign.end,
              style: const TextStyle(color: ink, fontWeight: FontWeight.w600,
                fontFeatures: [ui.FontFeature.tabularFigures()]))),
          ]),
        ]),
    ));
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
      Icon(icon, color: color, size: 16), const SizedBox(width: 6),
      Flexible(child: Text(label, style: const TextStyle(color: Color(0xFFB9C8DC), fontSize: 12))),
    ]),
    const SizedBox(height: 8),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
      child: Text(value == null ? '••••••' : idr(value!),
        style: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w600,
          fontFeatures: const [ui.FontFeature.tabularFigures()]))),
  ]);
}
