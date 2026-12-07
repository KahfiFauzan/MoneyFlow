import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/shared/workspace_motion.dart';

void main(){
  for(final reduced in [false,true]){
    testWidgets('press feedback and original action, reduced motion: $reduced',(tester)async{
      var taps=0;
      await tester.pumpWidget(MaterialApp(home:Scaffold(body:Builder(builder:(context)=>
        MediaQuery(data:MediaQuery.of(context).copyWith(disableAnimations:reduced),
          child:Center(child:PressMotion(child:TextButton(onPressed:()=>taps++,
            child:const Text('Choose')))))))));
      final transform=find.byKey(const ValueKey('press-motion-transform'));
      final gesture=await tester.startGesture(tester.getCenter(find.text('Choose')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds:120));
      final scale=tester.widget<Transform>(transform).transform.storage[0];
      expect(scale,closeTo(reduced?1:.965,.001));
      await gesture.up();await tester.pumpAndSettle();
      expect(taps,1);
      expect(tester.widget<Transform>(transform).transform.storage[0],closeTo(1,.001));
      expect(tester.takeException(),isNull);
    });
  }
}
