import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/mobile_dock.dart';
import 'package:moneyflow/shared/flow_glyph.dart';

void main(){
  for(final width in [320.0,390.0,768.0]){
    testWidgets('custom glass dock fits and dispatches every action at $width',(tester) async {
      tester.view.physicalSize=Size(width,760);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int selected=0, added=0, explored=0;
      await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:Align(alignment:Alignment.bottomCenter,child:StatefulBuilder(
          builder:(context,update)=>MobileDock(selected:selected,assistantIndex:6,
            onSelect:(i)=>update(()=>selected=i),onAdd:()=>added++,onExplore:()=>explored++))))));
      await tester.pumpAndSettle();
      expect(find.byType(FlowGlyph),findsNWidgets(5));
      expect(find.byType(BackdropFilter),findsOneWidget);
      await tester.tap(find.text('Dompet'));await tester.pumpAndSettle();expect(selected,2);
      expect(find.text('Tagihan'),findsNothing);
      await tester.tap(find.text('Beranda'));await tester.pumpAndSettle();expect(selected,0);
      await tester.tap(find.text('Jelajah'));await tester.pumpAndSettle();expect(explored,1);expect(selected,0);
      await tester.tap(find.text('Asisten'));await tester.pumpAndSettle();expect(selected,6);
      await tester.tap(find.text('Beranda'));await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Catat')).dx,closeTo(width/2,.5));
      await tester.tap(find.text('Catat'));await tester.pumpAndSettle();expect(added,1);expect(selected,0);
      expect(tester.takeException(),isNull);
    });
  }
}
