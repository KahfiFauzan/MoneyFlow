import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/analytics/presentation/analytics_page.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/subscriptions/domain/subscription.dart';
import 'package:moneyflow/features/subscriptions/presentation/subscriptions_page.dart';

void main() {
  testWidgets('reports expose all four periods and wallet scope', (tester) async {
    final now=DateTime(2026,12,7);
    final summary=FinanceSummary([
      FinanceEntry(id:'a',title:'BCA meal',amount:-10000,category:'Makan',wallet:'BCA',date:now),
      FinanceEntry(id:'b',title:'Mandiri ride',amount:-20000,category:'Transport',wallet:'Mandiri',date:now),
    ],now:now);
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:AnalyticsPage(summary:summary,initialWallet:'BCA',wallets:const ['BCA','Mandiri']))));
    await tester.pumpAndSettle();
    for(final label in ['1B','3B','6B','12B']) {
      expect(find.text(label),findsOneWidget);
    }
    await tester.tap(find.text('1B'));await tester.pumpAndSettle();
    expect(find.text('BCA'),findsWidgets);
    expect(find.text('Transport'),findsNothing);
    expect(tester.takeException(),isNull);
  });
  testWidgets('subscriptions show only selected wallet', (tester) async {
    final now=DateTime.now();
    final rows=[
      Subscription(id:'a',name:'Netflix',service:'custom',amount:10000,wallet:'BCA',cycle:BillingCycle.monthly,due:now,anchorDay:now.day),
      Subscription(id:'b',name:'Spotify',service:'custom',amount:20000,wallet:'Mandiri',cycle:BillingCycle.monthly,due:now,anchorDay:now.day),
    ];
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:SubscriptionsPage(rows:rows,wallets:const ['BCA','Mandiri'],initialWallet:'BCA',
        onSave:(_)async{},onActive:(_,_)async{},onDelete:(_)async{},onPaid:(_)async{}))));
    await tester.pumpAndSettle();
    expect(find.text('BCA'),findsWidgets);
    expect(find.text('Spotify'),findsNothing);
    expect(tester.takeException(),isNull);
  });
}
