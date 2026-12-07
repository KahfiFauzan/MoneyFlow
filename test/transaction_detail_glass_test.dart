import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/fintech_surface.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/presentation/transaction_detail.dart';

void main(){
  for(final dark in [false,true]){
    testWidgets('opaque compact detail and edit action in ${dark?'dark':'light'} theme',(tester)async{
      tester.view.physicalSize=const Size(900,600);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final entry=FinanceEntry(id:'1',title:'Makan siang',amount:-28000,
        wallet:'BCA',category:'Makanan',date:DateTime(2026,12,7));
      FinanceEntry? edited;
      await tester.pumpWidget(ShadApp(theme:dark?AppTheme.dark:AppTheme.light,
        materialThemeBuilder:AppTheme.material,home:Scaffold(body:Center(child:Builder(
          builder:(context)=>TextButton(onPressed:()=>openTransactionDetail(context,entry,onEdit:(v)=>edited=v),
            child:const Text('Open detail')))))));
      await tester.tap(find.text('Open detail'));
      await tester.pumpAndSettle();
      final surface=find.byKey(const ValueKey('transaction-detail-surface'));
      expect(surface,findsOneWidget);
      expect(tester.widget<FrostedSurface>(surface).tintOpacity,1);
      expect(tester.getSize(surface).width,lessThanOrEqualTo(400));
      expect(tester.getSize(surface).height,lessThanOrEqualTo(492));
      final fills=tester.widgetList<DecoratedBox>(find.descendant(of:surface,matching:find.byType(DecoratedBox)))
        .map((w)=>w.decoration).whereType<BoxDecoration>().where((d)=>d.gradient!=null);
      expect(fills,isNotEmpty);
      expect(fills.first.gradient!.colors.every((c)=>c.a==1),isTrue);
      expect(find.byType(BackdropFilter),findsNothing);
      await tester.tap(find.text('Ubah transaksi'));
      await tester.pumpAndSettle();
      expect(edited,entry);
      expect(surface,findsNothing);
      expect(tester.takeException(),isNull);
    });
  }
  testWidgets('compact detail closes on small screen',(tester)async{
    tester.view.physicalSize=const Size(320,600);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(
        onPressed:()=>openTransactionDetail(context,FinanceEntry(id:'2',title:'Transportasi',
          amount:-45000,wallet:'BCA',category:'Transportasi',date:DateTime(2026,12,7))),
        child:const Text('Open detail'))))));
    await tester.tap(find.text('Open detail'));await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('transaction-detail-surface')),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('close-transaction-detail')));await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('transaction-detail-surface')),findsNothing);
    expect(tester.takeException(),isNull);
  });
}
