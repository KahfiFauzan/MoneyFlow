import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/dashboard/presentation/budget_progress.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('budget progress clamps fill but retains the real over-budget amount', (tester) async {
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:BudgetProgress(spent:150000,budget:100000,onEdit:(){}))));
    await tester.pumpAndSettle();
    expect(find.text('150%'),findsOneWidget);
    expect(find.text('Melebihi batas Rp 50.000'),findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,1);
    expect(tester.takeException(),isNull);
  });
  testWidgets('unset budget has no fabricated percentage or progress', (tester) async {
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:BudgetProgress(spent:150000,budget:null,onEdit:(){}))));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator),findsNothing);
    expect(find.text('Atur'),findsOneWidget);
  });
}
