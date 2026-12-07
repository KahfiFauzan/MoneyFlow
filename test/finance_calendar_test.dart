import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/calendar/presentation/finance_calendar.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/subscriptions/domain/subscription.dart';

void main(){
  for(final width in [320.0,393.0,1024.0]){
    testWidgets('calendar date selection and month navigation at $width',(tester)async{
      tester.view.physicalSize=Size(width,900);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now=DateTime(2026,12,31);
      DateTime? recorded;
      await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:FinanceCalendar(summary:FinanceSummary([
          FinanceEntry(id:'1',title:'Test lunch',category:'Makanan',wallet:'BCA',amount:-5000,date:DateTime(2026,12,7,13)),
        ],now:now),subscriptions:[
          Subscription(id:'a',name:'Spotify',service:'spotify',amount:55000,wallet:'BCA',
            cycle:BillingCycle.monthly,due:DateTime(2026,12,7),anchorDay:7),
        ],financing:const [],onRecord:(date)=>recorded=date,onRecurring:(){}))));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('calendar-month-grid')),findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('calendar-day-2026-12-07')));
      await tester.pumpAndSettle();
      expect(find.text('7 Des 2026'),findsWidgets);
      expect(find.text('Spotify'),findsOneWidget);
      expect(find.text('Test lunch'),findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('calendar-record')));
      await tester.tap(find.byKey(const ValueKey('calendar-record')));
      expect(recorded,DateTime(2026,12,7));
      await tester.ensureVisible(find.byTooltip('Bulan berikutnya'));
      await tester.tap(find.byTooltip('Bulan berikutnya'));await tester.pumpAndSettle();
      expect(find.text('Jan 2027'),findsOneWidget);
      expect(find.text('7 Jan 2027'),findsWidgets);
      await tester.tap(find.text('Hari ini'));await tester.pumpAndSettle();
      expect(find.text('31 Des 2026'),findsWidgets);
      expect(tester.takeException(),isNull);
    });
  }
}
