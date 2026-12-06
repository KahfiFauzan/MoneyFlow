import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/assistant/data/assistant_client.dart';
import 'package:moneyflow/features/assistant/presentation/assistant_page.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _FakeWorker extends AssistantClient {
  int checks = 0;
  @override
  Future<void> checkHealth() async { checks++; }
}

void main() {
  testWidgets('cloud mode uses explicit inline opt-in without a modal', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final worker = _FakeWorker();
    await tester.pumpWidget(ShadApp(theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: AssistantPage(summary: FinanceSummary([]), budget: null, client: worker))));
    await tester.pumpAndSettle();
    expect(worker.checks, 0);
    expect(find.textContaining('Opsional: Aktifkan Cloud AI'), findsOneWidget);
    await tester.tap(find.text('Aktifkan Cloud AI'));
    await tester.pumpAndSettle();
    expect(worker.checks, 1);
    expect(find.text('Pakai lokal'), findsOneWidget);
    expect(find.text('Gunakan AI online?'), findsNothing);
    await tester.tap(find.text('Pakai lokal'));
    await tester.pumpAndSettle();
    expect(find.text('Aktifkan Cloud AI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
