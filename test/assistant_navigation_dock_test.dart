import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/mobile_dock.dart';

void main(){
  testWidgets('secondary pages have no false active destination',(tester)async{
    var page=5;
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:StatefulBuilder(builder:(context,update)=>Align(
        alignment:Alignment.bottomCenter,child:MobileDock(selected:page,assistantIndex:6,
          onSelect:(i)=>update(()=>page=i),onAdd:(){},onExplore:(){}))))));
    await tester.pumpAndSettle();
    final opacity=find.byKey(const ValueKey('dock-selection-opacity'));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity,0);
    await tester.tap(find.text('Beranda'));await tester.pumpAndSettle();
    expect(page,0);
    expect(tester.widget<AnimatedOpacity>(opacity).opacity,1);
    await tester.tap(find.text('Asisten'));await tester.pumpAndSettle();
    expect(page,6);expect(tester.widget<AnimatedOpacity>(opacity).opacity,1);
    expect(tester.takeException(),isNull);
  });
}
