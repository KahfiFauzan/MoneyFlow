import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/mobile_dock.dart';

void main(){
  testWidgets('moving dock and independent record action at 320px',(tester)async{
    tester.view.physicalSize=const Size(320,720);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var selected=0, records=0;
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:StatefulBuilder(builder:(context,update)=>Align(
        alignment:Alignment.bottomCenter,child:MobileDock(selected:selected,assistantIndex:6,
          onSelect:(i)=>update(()=>selected=i),onAdd:()=>records++,onExplore:(){}))))));
    await tester.pumpAndSettle();
    final capsule=find.byKey(const ValueKey('dock-sliding-selection'));
    final before=tester.widget<AnimatedPositioned>(capsule).left!;
    expect(find.text('Tagihan'),findsNothing);
    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    expect(selected,2);
    expect(tester.widget<AnimatedPositioned>(capsule).left!,greaterThan(before));
    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();
    expect(records,1);
    expect(selected,2);
    expect(tester.getCenter(find.text('Catat')).dx,closeTo(160,.5));
    expect(tester.takeException(),isNull);
  });
}
