import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/dashboard/presentation/home_wallet_deck.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';

void main(){
  for(final kind in [ui.PointerDeviceKind.touch,ui.PointerDeviceKind.mouse]){
    testWidgets('home renders saved wallet art and supports $kind drag, arrows, detail',(tester)async{
      tester.view.physicalSize=const Size(393,852);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Wallet? opened;
      await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:Padding(padding:const EdgeInsets.all(16),child:HomeWalletDeck(
          wallets:const [
            Wallet(id:'bca',name:'BCA',type:'Bank',cardPreset:'bca-xpresi'),
            Wallet(id:'mandiri',name:'Mandiri',type:'Bank',cardPreset:'mandiri-gold'),
            Wallet(id:'blu',name:'blu',type:'Bank',cardPreset:'blu'),
          ],
          summary:FinanceSummary(const []),accountName:'Kahfi',compact:true,onOpenAll:(){},onOpen:(wallet)=>opened=wallet)))));
      await tester.pumpAndSettle();
      expect(find.byType(BankCardPreview),findsOneWidget);
      expect(tester.getSize(find.byType(BankCardPreview)).width,greaterThanOrEqualTo(330));
      expect(tester.widget<BankCardPreview>(find.byType(BankCardPreview)).preset?.id,'bca-xpresi');
      final bounds=tester.getRect(find.byKey(const ValueKey('home-wallet-swipe')));
      final gesture=await tester.startGesture(Offset(bounds.center.dx+80,bounds.center.dy),kind:kind);
      for(final delta in [30.0,45.0,45.0,45.0]){
        await gesture.moveBy(Offset(-delta,0));
        await tester.pump(const Duration(milliseconds:60));
      }
      await gesture.up();await tester.pumpAndSettle();
      expect(find.text('2 / 3'),findsOneWidget);
      expect(tester.widget<BankCardPreview>(find.byType(BankCardPreview)).preset?.id,'mandiri-gold');
      await tester.tap(find.byKey(const ValueKey('home-wallet-open-mandiri')));
      expect(opened?.id,'mandiri');
      await tester.tap(find.byTooltip('Dompet berikutnya'));await tester.pumpAndSettle();
      expect(find.text('3 / 3'),findsOneWidget);
      expect(tester.takeException(),isNull);
    });
  }
}
