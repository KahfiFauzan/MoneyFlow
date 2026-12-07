import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/dashboard/presentation/finance_dashboard.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
void main(){
  for(final width in [320.0,768.0,1200.0]){
    testWidgets('v5 dashboard at $width has working calculator, privacy and real spending',(tester)async{
      tester.view.physicalSize=Size(width,900);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var opened=0,explored=0;
      var hidden=false;
      final summary=FinanceSummary([
        FinanceEntry(id:'1',title:'Income',category:'Gaji',wallet:'Bank A',amount:1000000,date:DateTime(2026,12,1)),
        FinanceEntry(id:'2',title:'Lunch',category:'Makanan',wallet:'Bank A',amount:-100000,date:DateTime(2026,12,2)),
      ],now:DateTime(2026,12,3));
      await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:StatefulBuilder(builder:(context,update)=>FinanceDashboard(summary:summary,
          wallets:const [Wallet(id:'bank',name:'Bank A',type:'Bank')],plans:const [],hidden:hidden,
          onToggle:()=>update(()=>hidden=!hidden),budget:const Text('Budget panel'),onAdd:(){},
          onWallets:(){},onTransactions:(){},onAnalytics:(){},onSubscriptions:(){},
          onBills:(){},onSimulation:()=>opened++,onExplore:()=>explored++)))));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('moneyflow-dashboard-v5')),findsOneWidget);
      if(width<660){
        expect(find.text('Fitur utama'),findsOneWidget);
        final all=find.text('Semua fitur');
        await tester.ensureVisible(all);await tester.pumpAndSettle();
        await tester.tap(all.hitTestable());await tester.pumpAndSettle();
        expect(explored,1);
      }
      final calculate=find.text('Simulasi');
      await tester.ensureVisible(calculate);
      await tester.pumpAndSettle();
      expect(calculate.hitTestable(),findsOneWidget);
      await tester.tap(calculate.hitTestable());
      await tester.pumpAndSettle();
      expect(opened,1);
      if(width<660){
        final more=find.byKey(const ValueKey('dashboard-more'));
        await tester.ensureVisible(more);await tester.pumpAndSettle();
        await tester.tap(find.text('Anggaran & ringkasan').hitTestable());await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Makanan'));
      await tester.pumpAndSettle();
      expect(find.text('100%'),findsOneWidget);
      final privacy=find.byKey(const ValueKey('dashboard-balance-privacy'));
      // The list virtualizes its first child when the expanded summary is
       // scrolled down. Scroll back before asserting the actual privacy control.
       if(width<660){
         await tester.scrollUntilVisible(privacy,-280,
           scrollable:find.byType(Scrollable).first,maxScrolls:40);
       }else{
         await tester.ensureVisible(privacy);
       }
      await tester.pumpAndSettle();
      expect(privacy.hitTestable(),findsOneWidget);
      await tester.tap(privacy.hitTestable());
      await tester.pumpAndSettle();
      expect(hidden,isTrue);
      expect(find.byTooltip('Tampilkan nominal ringkasan'),findsOneWidget);
      expect(find.text('Rp 900.000'),findsNothing);
      expect(find.text('Rp 100.000'),findsNothing);
      expect(find.text('Makanan'),findsNothing);
      expect(tester.takeException(),isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
