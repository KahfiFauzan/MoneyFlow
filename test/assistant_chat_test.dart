import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/assistant/presentation/assistant_page.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('voice draft can be edited before sending and never sends automatically',(tester)async{
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:AssistantPage(summary:FinanceSummary([]),budget:null,previewMode:true,
        voiceInput:(_)async=>'Bagaimana arus kas saya?'))));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dikte suara'));await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text,'Bagaimana arus kas saya?');
    expect(find.textContaining('arus kas bersih Rp 0'),findsNothing);
    await tester.tap(find.byTooltip('Kirim pesan'));await tester.pumpAndSettle();
    expect(find.textContaining('arus kas bersih Rp 0'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('local chatbot responds to a prompt without Firebase', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: AssistantPage(summary: FinanceSummary([]), budget: 1000000,
        previewMode: true, subscriptions: const []))));
    await tester.pumpAndSettle();
    expect(find.text('Demo lokal'), findsOneWidget);
    await tester.ensureVisible(find.text('Arus kas bulan ini'));
    await tester.tap(find.text('Arus kas bulan ini'));
    await tester.pumpAndSettle();
    expect(find.text('Bagaimana arus kas saya?'), findsOneWidget);
    expect(find.textContaining('arus kas bersih Rp 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Chat baru'));
    await tester.pumpAndSettle();
    expect(find.text('Arus kas bulan ini'), findsOneWidget);
  });
}
