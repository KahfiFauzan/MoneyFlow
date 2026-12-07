import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/fintech_surface.dart';
import 'package:moneyflow/features/assistant/presentation/assistant_page.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';

void main(){
  for(final dark in [false,true]){
    testWidgets('assistant glass chat and fixed composer in ${dark?'dark':'light'} mode',(tester)async{
      tester.view.physicalSize=const Size(390,844);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ShadApp(theme:dark?AppTheme.dark:AppTheme.light,
        materialThemeBuilder:AppTheme.material,home:Scaffold(body:GlassWorkspace(
          animateColors:false,child:AssistantPage(summary:FinanceSummary([]),budget:null,previewMode:true)))));
      await tester.pumpAndSettle();
      expect(find.byType(GlassHero),findsOneWidget);
      expect(find.byType(BackdropFilter),findsNothing);
      await tester.enterText(find.byKey(const ValueKey('assistant-message-input')),'Bagaimana arus kas saya?');
      await tester.pumpAndSettle(); // Let the text listener enable the send control.
      await tester.tap(find.byTooltip('Kirim pesan'));
      await tester.pumpAndSettle();
      expect(find.textContaining('arus kas bersih Rp 0'),findsOneWidget);
      expect(find.text('Data lokal'),findsOneWidget);
      expect(find.byTooltip('Salin jawaban'),findsOneWidget);
      expect(find.byKey(const ValueKey('assistant-message-input')).hitTestable(),findsOneWidget);
      expect(tester.takeException(),isNull);
    });
  }
}
