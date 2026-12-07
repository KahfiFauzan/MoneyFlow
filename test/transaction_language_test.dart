import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/moneyflow_language.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/presentation/transactions_page.dart';

void main(){
  for(final width in [320.0,393.0]){
    testWidgets('transaction filters and language switch at $width',(tester)async{
      tester.view.physicalSize=Size(width,852);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var english=false;
      final now=DateTime.now();
      final entries=[
        FinanceEntry(id:'1',title:'Lunch',amount:-25000,wallet:'BCA',category:'Makanan',date:now),
        FinanceEntry(id:'2',title:'Monthly salary',amount:750000,wallet:'Mandiri',category:'Gaji',date:now),
      ];
      await tester.pumpWidget(StatefulBuilder(builder:(context,update)=>MoneyFlowLanguage(
        english:english,onChange:(v)=>update(()=>english=v),child:ShadApp(theme:AppTheme.light,
          materialThemeBuilder:AppTheme.material,home:Scaffold(appBar:AppBar(actions:const [LanguageSwitch()]),
            body:TransactionsPage(entries:entries,walletNames:const ['BCA','Mandiri','Empty wallet'],
              onAdd:(){},onEdit:(_){},onDelete:(_){}))))));
      await tester.pumpAndSettle();
      expect(find.text('Aktivitas'),findsOneWidget);
      expect(find.text('Lunch'),findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('transaction-filter-button')));await tester.pumpAndSettle();
      await tester.tap(find.text('BCA'));await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('apply-transaction-filters')));await tester.pumpAndSettle();
      expect(find.text('Lunch'),findsOneWidget);
      expect(find.text('Monthly salary'),findsNothing);
      await tester.tap(find.byKey(const ValueKey('language-switch')));await tester.pumpAndSettle();
      await tester.tap(find.text('English'));await tester.pumpAndSettle();
      expect(english,isTrue);
      expect(find.text('Activity'),findsOneWidget);
      expect(find.text('Search transactions'),findsOneWidget);
      expect(find.text('All dates · BCA'),findsOneWidget);
      expect(find.text('Lunch'),findsOneWidget);
      expect(find.text('BCA · Food'),findsOneWidget);
      expect(find.text('Monthly salary'),findsNothing);
      await tester.tap(find.text('Reset'));await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('transaction-kind-income')));await tester.pumpAndSettle();
      expect(find.text('Monthly salary'),findsOneWidget);
      expect(find.text('Lunch'),findsNothing);
      await tester.tap(find.byKey(const ValueKey('language-switch')));await tester.pumpAndSettle();
      await tester.tap(find.text('Bahasa Indonesia'));await tester.pumpAndSettle();
      expect(english,isFalse);
      expect(find.text('Aktivitas'),findsOneWidget);
      expect(find.text('Monthly salary'),findsOneWidget);
      expect(tester.takeException(),isNull);
    });
  }
}
