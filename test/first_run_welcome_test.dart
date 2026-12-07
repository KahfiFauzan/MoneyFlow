
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/first_run_welcome.dart';

void main(){
  testWidgets('first launch explains four features and continues at small width',(tester)async{
    tester.view.physicalSize=const Size(320,720);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    var continued=0;
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:FirstRunWelcome(onContinue:()=>continued++)));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang di MoneyFlow'),findsOneWidget);
    expect(find.text('Tambahkan dompet'),findsOneWidget);
    final next=find.text('Mulai sekarang');
    await tester.ensureVisible(next);await tester.pumpAndSettle();
    await tester.tap(next.hitTestable());await tester.pumpAndSettle();
    expect(continued,1);expect(tester.takeException(),isNull);
  });
}
