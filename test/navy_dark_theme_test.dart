import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/fintech_surface.dart';
import 'package:moneyflow/features/dashboard/presentation/finance_dashboard.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';

double contrast(Color a,Color b){
  final x=a.computeLuminance(),y=b.computeLuminance();
  return x>y?(x+.05)/(y+.05):(y+.05)/(x+.05);
}
void main(){
  test('dark palette has coherent blue surfaces and readable text',(){
    final s=AppTheme.dark.colorScheme;
    expect(s.background,const Color(0xFF0C1523));
    expect(s.card,const Color(0xFF18283D));
    expect(s.card.computeLuminance(),greaterThan(s.background.computeLuminance()));
    expect(contrast(s.foreground,s.card),greaterThan(4.5));
    expect(contrast(s.mutedForeground,s.card),greaterThan(4.5));
    expect(contrast(s.primaryForeground,s.primary),greaterThan(4.5));
    expect(AppTheme.light.colorScheme.card,Colors.white);
  });
  testWidgets('mobile balance uses the navy card and Cupertino privacy icon',(tester)async{
    tester.view.physicalSize=const Size(393,852);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:FinanceDashboard(summary:FinanceSummary(const []),wallets:const [],plans:const [],hidden:false,
        onToggle:(){},budget:const SizedBox.shrink(),onAdd:(){},onWallets:(){},
        onTransactions:(){},onAnalytics:(){},onSubscriptions:(){}))));
    await tester.pumpAndSettle();
    final panel=find.byKey(const ValueKey('home-overview-stage'));
    expect(tester.widget<GlassHero>(panel).radius,24);
    expect(find.descendant(of:panel,matching:find.byType(BackdropFilter)),findsOneWidget);
    final amount=find.text('Rp 0').first;
    expect(tester.widget<Text>(amount).style?.fontSize,42);
    final button=tester.widget<IconButton>(find.byKey(const ValueKey('dashboard-balance-privacy')));
    expect((button.icon as Icon).icon,CupertinoIcons.eye);
    expect(tester.takeException(),isNull);
  });
}
