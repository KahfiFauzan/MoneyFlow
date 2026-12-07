import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/fintech_surface.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/savings_scenario.dart';

class SavingsScenarioPanel extends StatefulWidget {
  const SavingsScenarioPanel({super.key, required this.summary, required this.onPrompt});
  final FinanceSummary summary;
  final ValueChanged<String> onPrompt;

  @override
  State<SavingsScenarioPanel> createState() => _SavingsScenarioPanelState();
}

class _SavingsScenarioPanelState extends State<SavingsScenarioPanel> {
  int percent = 10;
  @override
  Widget build(BuildContext context) {
    final scenario = SavingsScenario.fromSummary(widget.summary, percent);
    if (scenario == null) return const SizedBox.shrink();
    final colors = ShadTheme.of(context).colorScheme;
    return FrostedSurface(radius: 14, padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Simulasi hemat', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 5),
        Text('Kurangi kategori terbesar: ${scenario.category}',
          style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Text('Target pengurangan', style: TextStyle(fontSize: 12,
            color: colors.mutedForeground))),
          Text('$percent%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
        ]),
        Slider(key: const ValueKey('savings-percent'), value: percent.toDouble(),
          min: 5, max: 50, divisions: 9, label: '$percent%', activeColor: colors.primary,
          onChanged: (value) => setState(() => percent = value.round())),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Potensi selisih', style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(idr(scenario.saving), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600))),
          ])),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Target kategori', style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(idr(scenario.target), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600))),
          ])),
        ]),
        const SizedBox(height: 12),
        ShadButton.outline(expands: true, height: 42, onPressed: () =>
          widget.onPrompt('Simulasi hemat $percent% kategori terbesar'),
          child: const FittedBox(fit: BoxFit.scaleDown, child: Text('Bahas simulasi di chat'))),
        const SizedBox(height: 6),
        Text('Simulasi lokal, tidak mengubah transaksi.', style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
      ]));
  }
}
