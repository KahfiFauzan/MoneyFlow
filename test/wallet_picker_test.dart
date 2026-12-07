import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/wallet_picker.dart';

void main(){
  testWidgets('all wallets can be searched and selected, and hidden amounts stay hidden',(tester)async{
    final wallets=List.generate(12,(i)=>Wallet(id:'wallet-$i',name:'Rekening $i',type:'Bank'));
    final balances={for(var i=0;i<12;i++)'Rekening $i':10000.0*(i+1)};
    String? selected;
    var hidden=false;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(
        onPressed:()async{selected=await chooseWallet(context,wallets,'wallet-0',balances:balances,hidden:hidden);},
        child:const Text('Choose'))))));
    await tester.tap(find.text('Choose'));await tester.pumpAndSettle();
    expect(find.text('Sedang dipilih'),findsOneWidget);
    await tester.enterText(find.byType(EditableText),'Rekening 11');
    await tester.pumpAndSettle();
    expect(find.text('Rp 120.000'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pick-wallet-wallet-11')));
    await tester.pumpAndSettle();
    expect(selected,'wallet-11');
    hidden=true;
    await tester.tap(find.text('Choose'));await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText),'Rekening 11');await tester.pumpAndSettle();
    expect(find.text('Rp 120.000'),findsNothing);
    expect(find.text('••••••'),findsOneWidget);
    expect(tester.takeException(),isNull);
    await tester.tap(find.byKey(const ValueKey('pick-wallet-wallet-11')));
    await tester.pumpAndSettle();
  });
}
