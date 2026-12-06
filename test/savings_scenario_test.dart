import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/assistant/domain/savings_scenario.dart';
import 'package:moneyflow/features/assistant/presentation/savings_scenario_panel.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final date = DateTime(2026,12,6);
  final summary = FinanceSummary([
    FinanceEntry(id: 'a', title: 'Belanja', amount: -200000, category: 'Belanja', wallet: 'OVO', date: date),
    FinanceEntry(id: 'b', title: 'Makan', amount: -50000, category: 'Makanan', wallet: 'OVO', date: date),
    FinanceEntry(id: 'c', title: 'Transfer', amount: -500000, category: 'Transfer', wallet: 'OVO',
      date: date, transferId: 'pair'),
  ], now: date);

  test('saving scenarios use the largest expense category, excluding transfers', () {
    final scenario = SavingsScenario.fromSummary(summary, 15)!;
    expect(scenario.category, 'Belanja');
    expect(scenario.saving, 30000);
    expect(scenario.target, 170000);
    expect(SavingsScenario.fromSummary(summary, 90), isNull);
    expect(SavingsScenario.fromSummary(FinanceSummary([]), 10), isNull);
    expect(SavingsScenario.answer('Simulasi hemat 15% kategori terbesar', summary),
      contains('Rp 30.000'));
    expect(SavingsScenario.answer('Saldo', summary), isNull);
    expect(summary.monthExpense, 250000);
  });

  testWidgets('slider changes actual scenario and sends selected percentage', (tester) async {
    tester.view.physicalSize = const Size(320,720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    String? prompt;
    await tester.pumpWidget(ShadApp(theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(16),
        child: SavingsScenarioPanel(summary: summary, onPrompt: (value) => prompt = value)))));
    await tester.pumpAndSettle();
    expect(find.text('Rp 20.000'), findsOneWidget);
    final slider = tester.widget<Slider>(find.byKey(const ValueKey('savings-percent')));
    slider.onChanged!(25);
    await tester.pumpAndSettle();
    expect(find.text('Rp 50.000'), findsOneWidget);
    await tester.tap(find.text('Bahas simulasi di chat'));
    await tester.pumpAndSettle();
    expect(prompt, 'Simulasi hemat 25% kategori terbesar');
    expect(tester.takeException(), isNull);
  });
}
