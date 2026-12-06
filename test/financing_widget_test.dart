import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/financing/domain/financing_plan.dart';
import 'package:moneyflow/features/financing/presentation/financing_page.dart';
import 'package:moneyflow/features/financing/presentation/financing_editor.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('installment tracker confirms a payment and filters completed plans', (tester) async {
    tester.view.physicalSize=const Size(320,720);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var row=FinancingPlan(id:'one',provider:'SPayLater',name:'Tagihan contoh',
      price:300000,downPayment:0,fee:0,months:1,rate:0,
      period:InterestPeriod.monthly,method:InterestMethod.flat,firstDue:DateTime.now());
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:StatefulBuilder(builder:(context,update)=>FinancingPage(
        plans:[row],onSave:(_) async {},onRemove:(_) async {},
        onPaid:(p) async => update(()=>row=p.copyWith(paid:p.paid+1)))))));
    await tester.pumpAndSettle();
    final pay=find.text('Tandai sudah dibayar');
    await tester.ensureVisible(pay);
    await tester.pumpAndSettle();
    expect(pay.hitTestable(),findsOneWidget);
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(find.text('Tandai angsuran sudah dibayar?'),findsOneWidget);
    expect(row.complete,isFalse);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(row.complete,isFalse);
    await tester.ensureVisible(pay);
    await tester.pumpAndSettle();
    await tester.tap(pay.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Tandai angsuran sudah dibayar?'),findsOneWidget);
    await tester.tap(find.text('Sudah dibayar'));
    await tester.pumpAndSettle();
    expect(row.complete,isTrue);
    expect(find.text('Pembayaran dicatat.'),findsOneWidget);
    // Let the real confirmation toast expire before interacting with the filter.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    final completedFilter=find.text('Lunas');
    await tester.ensureVisible(completedFilter);
    await tester.pumpAndSettle();
    expect(completedFilter.hitTestable(),findsOneWidget);
    await tester.tap(completedFilter);
    await tester.pumpAndSettle();
    expect(find.text('Tagihan contoh'),findsOneWidget);
    expect(find.text('Tandai sudah dibayar'),findsNothing);
    expect(tester.takeException(),isNull);
  });

  testWidgets('calculator saves actual user-provided nominal', (tester) async {
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FinancingPlan? saved;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>Center(child:TextButton(
        onPressed:()=>openFinancingEditor(context,onSave:(row) async {saved=row;}),
        child:const Text('Buka kalkulator')))))));
    await tester.tap(find.text('Buka kalkulator'));
    await tester.pumpAndSettle();
    final amount=find.descendant(of:find.byKey(const ValueKey('finance-Harga / nominal awal (Rp)')),
      matching:find.byType(EditableText));
    await tester.ensureVisible(amount);
    await tester.enterText(amount,'1200000');
    await tester.pumpAndSettle();
    final tenor=find.descendant(of:find.byKey(const ValueKey('finance-Tenor (bulan)')),
      matching:find.byType(EditableText));
    await tester.ensureVisible(tenor);
    await tester.enterText(tenor,'3');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan tagihan'));
    await tester.pumpAndSettle();
    expect(saved?.price,1200000);
    expect(saved?.months,3);
    expect(saved?.schedule.first.amount,400000);
    expect(tester.takeException(),isNull);
  });
}
