import 'dart:ui' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/subscriptions/domain/subscription.dart';
import 'package:moneyflow/features/subscriptions/presentation/subscription_carousel.dart';

void main(){
  for(final kind in [PointerDeviceKind.touch,PointerDeviceKind.mouse]){
    testWidgets('upcoming subscriptions swipe with $kind, arrows and detail tap',(tester)async{
      tester.view.physicalSize=const Size(390,844);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final rows=List.generate(3,(i)=>Subscription(id:'$i',name:'Service $i',service:'custom',wallet:'BCA',
        amount:10000*(i+1),cycle:BillingCycle.monthly,due:DateTime(2026,12,8+i),anchorDay:8+i));
      Subscription? selected;
      await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:Padding(padding:const EdgeInsets.all(16),child:SubscriptionCarousel(
          rows:rows,onSelect:(row)=>selected=row)))));
      await tester.pumpAndSettle();
      expect(find.text('1/3'),findsOneWidget);
      final carousel=find.byKey(const ValueKey('subscription-carousel'));
      final gesture=await tester.startGesture(tester.getCenter(carousel),kind:kind);
      await gesture.moveBy(const Offset(-290,0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('2/3'),findsOneWidget);
      await tester.tap(find.byTooltip('Langganan berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('3/3'),findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('upcoming-subscription-2')));
      expect(selected?.id,'2');
      await tester.tap(find.byTooltip('Langganan sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('2/3'),findsOneWidget);
      expect(tester.takeException(),isNull);
    });
  }
}
