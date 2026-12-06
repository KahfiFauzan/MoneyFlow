import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/getting_started.dart';
import 'package:moneyflow/shared/app_identity.dart';
import 'package:moneyflow/features/financing/presentation/financing_editor.dart';

void main(){
  testWidgets('guide can navigate directly to calculator', (tester) async {
    GuideDestination? result;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(onPressed:()async{result=await openMoneyFlowGuide(context);},child:const Text('Guide'))))));
    await tester.tap(find.text('Guide'));await tester.pumpAndSettle();
    expect(find.text('Kenali beranda'),findsOneWidget);
    for(var i=0;i<3;i++){await tester.tap(find.text('Berikutnya'));await tester.pumpAndSettle();}
    expect(find.text('Hitung bunga dan cicilan'),findsOneWidget);
    await tester.tap(find.text('Buka fitur ini'));await tester.pumpAndSettle();
    expect(result,GuideDestination.simulation);
  });
  testWidgets('simulation does not save an installment',(tester)async{
    var writes=0;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(onPressed:()=>openFinancingEditor(context,
        onSave:(_)async{writes++;},simulationOnly:true),child:const Text('Calculator'))))));
    await tester.tap(find.text('Calculator'));await tester.pumpAndSettle();
    expect(find.text('Kalkulator bunga & cicilan'),findsOneWidget);
    await tester.tap(find.text('Tutup simulasi'));await tester.pumpAndSettle();
    expect(writes,0);
    expect(tester.takeException(),isNull);
  });
  test('about uses full developer name',()=>expect(creatorCredit,'Created by Kahfi Fauzan Habibi'));
}
