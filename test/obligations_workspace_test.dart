import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/financing/presentation/obligations_workspace.dart';

void main(){
  testWidgets('both obligations tabs expose their own content', (tester) async {
    var selected=0;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:StatefulBuilder(builder:(context,update)=>ObligationsWorkspace(
        selected:selected,onChanged:(i)=>update(()=>selected=i),
        subscriptions:const Center(child:Text('Subscription records')),
        installments:const Center(child:Text('Installment records')))))));
    await tester.pumpAndSettle();
    expect(find.text('Subscription records').hitTestable(),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('obligations-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Installment records').hitTestable(),findsOneWidget);
    expect(find.text('Subscription records').hitTestable(),findsNothing);
    await tester.tap(find.byKey(const ValueKey('obligations-tab-0')));
    await tester.pumpAndSettle();
    expect(find.text('Subscription records').hitTestable(),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
