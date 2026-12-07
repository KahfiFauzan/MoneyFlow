import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/mobile_dock.dart';

void main(){
  testWidgets('assistant does not falsely select Explore in the mobile dock',(tester)async{
    var page=6;
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:StatefulBuilder(builder:(context,update)=>Align(
        alignment:Alignment.bottomCenter,child:MobileDock(selected:page,billsIndex:7,assistantIndex:6,
          onSelect:(i)=>update(()=>page=i),onAdd:(){},onExplore:(){}))))));
    await tester.pumpAndSettle();
    final opacity=find.byKey(const ValueKey('dock-selection-opacity'));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity,0);
    await tester.tap(find.text('Beranda'));await tester.pumpAndSettle();
    expect(page,0);
    expect(tester.widget<AnimatedOpacity>(opacity).opacity,1);
    expect(tester.takeException(),isNull);
  });
}
