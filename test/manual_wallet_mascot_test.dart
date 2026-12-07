import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/fintech_surface.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';
import 'package:moneyflow/features/wallets/presentation/manual_wallet_mascot.dart';

void main(){
  final art=find.byKey(const ValueKey('manual-wallet-mascot'));
  testWidgets('manual artwork has its own nonoverlapping amount area; bank artwork unchanged',(tester)async{
    for(final dark in [false,true]){
      await tester.pumpWidget(ShadApp(theme:dark?AppTheme.dark:AppTheme.light,materialThemeBuilder:AppTheme.material,
        home:Scaffold(body:Center(child:SizedBox(width:320,child:BankCardPreview(
          name:'Bismillah Kaya',type:'Lainnya',style:'Silver',balance:999999999999))))));
      await tester.pumpAndSettle();
      expect(art,findsOneWidget);
      expect(tester.getRect(find.byKey(const ValueKey('manual-wallet-amount'))).overlaps(tester.getRect(art)),isFalse);
      expect(find.text('Bismillah Kaya'),findsOneWidget);
      expect(tester.takeException(),isNull);
    }
    await tester.pumpWidget(ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Center(child:SizedBox(width:320,child:BankCardPreview(
        name:'BCA',type:'Bank',style:'Indigo',balance:1980000))))));
    await tester.pumpAndSettle();
    expect(art,findsNothing);
  });
  testWidgets('mascot plays once when active and remains static with motion paused',(tester)async{
    Widget app(bool animate)=>ShadApp(theme:AppTheme.dark,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:GlassWorkspace(animateColors:animate,child:const Center(child:SizedBox(
        width:320,child:BankCardPreview(name:'Bismillah Kaya',type:'Lainnya',style:'Navy',
          balance:1980000,animatedLight:true))))));
    ManualMascotPainter painter()=>tester.widget<CustomPaint>(art).painter! as ManualMascotPainter;
    await tester.pumpWidget(app(true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(painter().progress.value,greaterThan(0));
    expect(painter().progress.value,lessThan(1));
    await tester.pump(const Duration(seconds:2));
    expect(painter().progress.value,1);
    await tester.pump(const Duration(seconds:2));
    expect(painter().progress.value,1);
    await tester.pumpWidget(app(false));await tester.pumpAndSettle();
    expect(painter().progress.value,1);
    expect(tester.takeException(),isNull);
  });
}
