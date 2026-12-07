import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/wallet_showcase.dart';

void main(){
  for(final width in [320.0,390.0,768.0]){
    testWidgets('v4 wallet account selection, privacy and scroll at $width',(tester)async{
      tester.view.physicalSize=Size(width,844);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Wallet? opened;
      final wallets=[const Wallet(id:'bca',name:'BCA',type:'Bank',cardPreset:'bca-xpresi',cardStyle:'Indigo'),
        const Wallet(id:'mandiri',name:'Mandiri',type:'Bank',cardPreset:'mandiri-gold',cardStyle:'Gold')];
      final summary=FinanceSummary([FinanceEntry(id:'1',title:'Gaji',wallet:'BCA',category:'Gaji',amount:1200000,date:DateTime.now())]);
      await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:WalletShowcase(wallets:wallets,summary:summary,accountName:'Kahfi Fauzan Habibi',
          onAdd:(){},onRecord:(_){},onTransfer:(_){},onRecurring:(){},onAnalytics:(){},onDetail:(w)=>opened=w))));
      await tester.pumpAndSettle();
      expect(find.byType(DraggableScrollableSheet),findsNothing);
      expect(find.byType(PageView),findsNothing);
      final swipe=find.byKey(const ValueKey('wallet-swipe-area'));
      await tester.ensureVisible(swipe);
      await tester.drag(swipe,const Offset(-100,0));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('wallet-card-mandiri')),findsOneWidget);
      await tester.drag(swipe,const Offset(100,0));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('wallet-card-bca')),findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('mobile-wallet-mandiri')));
      await tester.tap(find.byKey(const ValueKey('mobile-wallet-mandiri')));
      await tester.pumpAndSettle();
      final card=find.byKey(const ValueKey('wallet-card-mandiri'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      expect(opened?.id,'mandiri');
      await tester.scrollUntilVisible(find.byTooltip('Sembunyikan nominal'),-200,scrollable:find.byType(Scrollable).first,maxScrolls:30);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sembunyikan nominal'));
      await tester.pumpAndSettle();
      expect(find.text('Rp 1.200.000'),findsNothing);
      await tester.ensureVisible(find.text('Daftar dompet'));
      await tester.tap(find.text('Daftar dompet'));await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-wallet-bca')));await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const ValueKey('wallet-card-bca')),150,scrollable:find.byType(Scrollable).first,maxScrolls:30);
      expect(find.byKey(const ValueKey('wallet-card-bca')),findsOneWidget);
      expect(find.text('Rp 1.200.000'),findsNothing);
      expect(tester.takeException(),isNull);
    });
  }
}
