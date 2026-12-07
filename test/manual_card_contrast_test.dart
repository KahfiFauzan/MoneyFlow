import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/wallets/domain/card_catalog.dart';
import 'package:moneyflow/features/wallets/presentation/card_finish.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';

double contrast(Color a,Color b){
  final x=a.computeLuminance(),y=b.computeLuminance();
  return x>y?(x+.05)/(y+.05):(y+.05)/(x+.05);
}
void main(){
  test('manual default and saved Navy are distinct from midnight canvas; bank colors are preserved',(){
    final p=CardCatalog.byId('custom')!;
    expect(p.finish,'Silver');
    expect(CardCatalog.resolveStyle(p,'custom','Navy'),'Navy');
    final canvas=AppTheme.dark.colorScheme.background;
    for(final style in ['Silver','Navy','Titanium']){
      final finish=CardFinish.resolve(p,style);
      expect(contrast(finish.base,canvas),greaterThan(3));
      expect(contrast(finish.base,finish.foreground),greaterThan(4.5));
    }
    expect(CardCatalog.issuerFinishes(p),containsAll(['Silver','Navy','Titanium','Cream']));
    expect(CardFinish.resolve(CardCatalog.byId('bca-xpresi')!,'Indigo').base,const Color(0xFF293D91));
    expect(CardFinish.resolve(CardCatalog.byId('bri-britama')!,'Navy').base,const Color(0xFF182D50));
  });
  for(final dark in [true,false]){
    testWidgets('manual card shows actual wallet name and balance in ${dark?'dark':'light'} mode',(tester)async{
      await tester.pumpWidget(ShadApp(theme:dark?AppTheme.dark:AppTheme.light,
        materialThemeBuilder:AppTheme.material,home:Scaffold(body:Center(child:BankCardPreview(
          name:'Bismillah Kaya',style:'Navy',type:'Lainnya',accountName:'Kahfi',balance:1980000)))));
      await tester.pumpAndSettle();
      expect(find.text('Bismillah Kaya'),findsOneWidget);
      expect(find.text('Rp 1.980.000'),findsOneWidget);
      expect(tester.takeException(),isNull);
    });
  }
}
