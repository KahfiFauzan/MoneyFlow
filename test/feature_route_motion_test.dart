import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/shared/workspace_motion.dart';

void main(){
  for(final reduced in [false,true]){
    testWidgets('task route opens and closes without losing underlying state; reduce motion=$reduced',(tester)async{
      var count=0;
      await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>
        MediaQuery(data:MediaQuery.of(context).copyWith(disableAnimations:reduced),
          child:Scaffold(body:StatefulBuilder(builder:(context,setState)=>Column(children:[
            TextButton(onPressed:()=>setState(()=>count++),child:Text('Count $count')),
            TextButton(onPressed:()=>pushFeature<void>(context,(context)=>Scaffold(
              appBar:AppBar(title:const Text('Feature')),body:TextButton(
                onPressed:()=>Navigator.pop(context),child:const Text('Close feature')))),
              child:const Text('Open feature')),
          ])))))));
      await tester.tap(find.text('Count 0'));await tester.pumpAndSettle();
      await tester.tap(find.text('Open feature'));await tester.pump();
      if(!reduced){
        await tester.pump(const Duration(milliseconds:100));
        final motion=find.byKey(const ValueKey('feature-route-slide'));
        expect(motion,findsOneWidget);
        final offset=tester.widget<SlideTransition>(motion).position.value.dy;
        expect(offset,greaterThan(0));expect(offset,lessThan(.085));
      }
      await tester.pumpAndSettle();expect(find.text('Feature'),findsOneWidget);
      await tester.tap(find.text('Close feature'));await tester.pump();
      if(!reduced){await tester.pump(const Duration(milliseconds:100));expect(find.byKey(const ValueKey('feature-route-slide')),findsOneWidget);}
      await tester.pumpAndSettle();
      expect(find.text('Count 1'),findsOneWidget);expect(find.text('Feature'),findsNothing);
      expect(tester.takeException(),isNull);
    });
  }
}
