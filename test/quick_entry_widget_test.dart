import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/quick_entry.dart';
import 'package:moneyflow/features/finance/presentation/quick_entry_page.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';

void main() {
  testWidgets('shared quick entry calculates and saves the selected wallet and date', (tester) async {
    tester.view.physicalSize = const Size(320,720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final date = DateTime(2026,12,6);
    TransactionDraft? saved;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>Center(child:ShadButton(
        onPressed:()=>openQuickEntry(context,wallets:['BCA','GoPay'],initialWallet:'GoPay',
          initialDate:date, recent:[FinanceEntry(id:'a',title:'Kopi',amount:-10000,
            wallet:'GoPay',category:'Makanan',date:date)],onSave:(draft) async {saved=draft;}),
        child:const Text('Buka catat')))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka catat'));
    await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
    expect(find.byKey(const ValueKey('entry-wallet-GoPay')),findsOneWidget);
    expect(find.byKey(const ValueKey('entry-wallet-balance-GoPay')),findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('entry-type-expense')));
    await tester.tap(find.byKey(const ValueKey('entry-type-expense')));
    await tester.pumpAndSettle();
    for(final digit in ['2','5','0','0','0','+','5','0','0','0']){
      final key=find.byKey(ValueKey('amount-$digit'));
      // Center the key inside the available scroll viewport, above the fixed save bar.
      if(key.evaluate().isEmpty){
        await tester.scrollUntilVisible(key,100,scrollable:find.byType(Scrollable).first);
      }
      await Scrollable.ensureVisible(tester.element(key),alignment:.5);
      await tester.pumpAndSettle();
      expect(key.hitTestable(),findsOneWidget,reason:'Key $digit must be reachable');
      await tester.tap(key.hitTestable());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Key $digit must not overflow');
    }
    final optional = find.text('Tambah judul (opsional)');
    await tester.scrollUntilVisible(optional, 120, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(optional);
    await tester.pumpAndSettle();
    expect(find.text('Sembunyikan judul'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('quick-entry-amount')), -180,
      scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Rp 30.000'),findsOneWidget);
    await tester.tap(find.text('Simpan transaksi'));
    await tester.pumpAndSettle();
    expect(saved?.amount,30000);
    expect(saved?.wallet,'GoPay');
    expect(saved?.category,'Makanan');
    expect(saved?.date,date);
    expect(saved?.signedAmount,-30000);
    expect(tester.takeException(),isNull);
  });
  testWidgets('transfer uses saved visual cards and keeps source and destination distinct',(tester)async{
    tester.view.physicalSize=const Size(393,852);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    TransactionDraft? saved;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>Center(child:TextButton(onPressed:()=>openQuickEntry(context,
        wallets:const ['BCA','Mandiri','Superbank'],walletCards:const [
          Wallet(id:'a',name:'BCA',type:'Bank',cardPreset:'bca-xpresi'),
          Wallet(id:'b',name:'Mandiri',type:'Bank',cardPreset:'mandiri-gold'),
          Wallet(id:'c',name:'Superbank',type:'Bank',cardPreset:'superbank'),
        ],initialWallet:'BCA',transfer:true,recent:[
          FinanceEntry(id:'balance-a',title:'Saldo awal',amount:100000,wallet:'BCA',category:'Gaji',date:DateTime(2026,12,1)),
          FinanceEntry(id:'balance-b',title:'Saldo awal',amount:20000,wallet:'Mandiri',category:'Gaji',date:DateTime(2026,12,1)),
        ],onSave:(draft)async{saved=draft;}),
        child:const Text('Buka transfer')))))));
    await tester.tap(find.text('Buka transfer'));await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('entry-source-BCA')),findsOneWidget);
    expect(find.byKey(const ValueKey('entry-target-BCA')),findsNothing);
    expect(find.byType(BankCardPreview),findsWidgets);
    await tester.ensureVisible(find.byKey(const ValueKey('entry-target-Mandiri')));
    await tester.tap(find.byKey(const ValueKey('entry-target-Mandiri')));await tester.pumpAndSettle();
    for(final digit in ['1','0','0','0']){
      final key=find.byKey(ValueKey('amount-$digit'));
      if(key.evaluate().isEmpty){await tester.scrollUntilVisible(key,100,scrollable:find.byType(Scrollable).first);}
      await tester.ensureVisible(key);await tester.tap(key);await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Simpan transaksi'));await tester.pumpAndSettle();
    expect(saved?.wallet,'BCA');expect(saved?.target,'Mandiri');expect(saved?.amount,1000);
    expect(tester.takeException(),isNull);
  });

}
