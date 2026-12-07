import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/dashboard/presentation/finance_dashboard.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';

void main(){
  for(final dark in [false,true]){
    testWidgets('one wallet is the only balance hero and privacy works in ${dark?'dark':'light'} mode',(tester)async{
      tester.view.physicalSize=const Size(390,844);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var hidden=false;
      final now=DateTime(2026,12,7);
      final summary=FinanceSummary([FinanceEntry(id:'1',title:'Saldo awal',amount:1980000,
        category:'Lainnya',wallet:'Bismillah Kaya',date:DateTime(2026,11,30))],now:now);
      final wallets=[const Wallet(id:'1',name:'Bismillah Kaya')];
      await tester.pumpWidget(ShadApp(theme:dark?AppTheme.dark:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:StatefulBuilder(builder:(context,update)=>FinanceDashboard(
          summary:summary,wallets:wallets,plans:const [],hidden:hidden,onToggle:()=>update(()=>hidden=!hidden),
          budget:const SizedBox.shrink(),onAdd:(){},onWallets:(){},onTransactions:(){},onAnalytics:(){},onSubscriptions:(){}
        )))));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-overview-stage')),findsNothing);
      expect(find.byKey(const ValueKey('home-monthly-flow')),findsOneWidget);
      expect(find.text('Rp 1.980.000'),findsOneWidget);
      expect(find.text('1 / 1'),findsNothing);
      expect(find.byType(BankCardPreview),findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('dashboard-balance-privacy')));await tester.pumpAndSettle();
      expect(find.text('Rp 1.980.000'),findsNothing);
      expect(tester.widget<BankCardPreview>(find.byType(BankCardPreview)).hideBalance,isTrue);
      expect(tester.takeException(),isNull);
    });
  }
  testWidgets('multiple wallets keep an aggregate balance panel',(tester)async{
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:FinanceDashboard(summary:FinanceSummary(const []),wallets:const [
        Wallet(id:'1',name:'BCA'),Wallet(id:'2',name:'Mandiri')],plans:const [],hidden:false,onToggle:(){},
        budget:const SizedBox.shrink(),onAdd:(){},onWallets:(){},onTransactions:(){},onAnalytics:(){},onSubscriptions:(){}))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-overview-stage')),findsOneWidget);
    expect(find.byKey(const ValueKey('home-monthly-flow')),findsNothing);
    expect(tester.takeException(),isNull);
  });
}
