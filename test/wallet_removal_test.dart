import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/domain/wallet_removal.dart';
import 'package:moneyflow/features/wallets/presentation/wallet_showcase.dart';
import 'package:moneyflow/features/wallets/presentation/wallet_removal_dialog.dart';

void main(){
  const a=Wallet(id:'a',name:'BCA',type:'Bank');
  const b=Wallet(id:'b',name:'Mandiri',type:'Bank');
  final history=[
    FinanceEntry(id:'1',title:'Gaji',wallet:'BCA',category:'Gaji',amount:100,date:DateTime(2026,12,1)),
    FinanceEntry(id:'2',title:'Makan',wallet:'BCA',category:'Makanan',amount:-100,date:DateTime(2026,12,2)),
    FinanceEntry(id:'3',title:'Gaji',wallet:'Mandiri',category:'Gaji',amount:500,date:DateTime(2026,12,2)),
  ];
  test('archive rejects nonzero balance and all linked subscriptions',(){
    expect(WalletRemovalCheck.fromEntries('BCA',history,0).allowed,isTrue);
    expect(WalletRemovalCheck.fromEntries('BCA',history,0).canDeletePermanently,isFalse);
    expect(WalletRemovalCheck.fromEntries('Unused',history,0).canDeletePermanently,isTrue);
    expect(WalletRemovalCheck.fromEntries('Unused',history,1).canDeletePermanently,isFalse);
    expect(()=>WalletRemovalCheck.fromEntries('Mandiri',history,0).requireAllowed(),throwsA(isA<WalletRemovalBlocked>()));
    expect(()=>WalletRemovalCheck.fromEntries('BCA',history,1).requireAllowed(),throwsA(isA<WalletRemovalBlocked>()));
    expect(a.withArchived(true).id,a.id);
    expect(a.withArchived(true).withArchived(false).archived,isFalse);
  });
  testWidgets('remove and restore selected wallet without changing history',(tester)async{
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var wallets=[a,b];
    final summary=FinanceSummary(history);
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:StatefulBuilder(builder:(context,update)=>WalletShowcase(
        wallets:wallets.where((w)=>!w.archived).toList(),archived:wallets.where((w)=>w.archived).toList(),
        summary:summary,onAdd:(){},onRecord:(_){},onTransfer:(_){},onRecurring:(){},onAnalytics:(){},onDetail:(_){},
        onArchive:(w)async{
          WalletRemovalCheck.fromEntries(w.name,history,0).requireAllowed();
          update(()=>wallets=wallets.map((v)=>v.id==w.id?v.withArchived(true):v).toList());
        },onRestore:(w)async=>update(()=>wallets=wallets.map((v)=>v.id==w.id?v.withArchived(false):v).toList()),
      )))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wallet-archive-list')));await tester.pumpAndSettle();
    expect(find.text('Belum ada dompet di arsip.'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('archive-empty-back')));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('archive-wallet-a')));await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));await tester.pumpAndSettle();
    expect(wallets.first.archived,isFalse);
    await tester.tap(find.byKey(const ValueKey('archive-wallet-a')));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-archive-wallet')));await tester.pumpAndSettle();
    expect(wallets.first.archived,isTrue);
    expect(find.byKey(const ValueKey('wallet-card-a')),findsNothing);
    expect(find.byKey(const ValueKey('wallet-card-b')),findsOneWidget);
    expect(summary.balance,500);
    expect(summary.entries.length,3);
    expect(find.text('Lihat arsip (1)'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wallet-archive-list')));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('restore-wallet-a')));await tester.pumpAndSettle();
    expect(wallets.first.archived,isFalse);
    expect(tester.takeException(),isNull);
  });

  testWidgets('permanent deletion is confirmed, protects history, and removes only empty archived wallet',(tester)async{
    final unused=const Wallet(id:'unused',name:'Unused',archived:true);
    final archived=[a.withArchived(true),unused];
    final summary=FinanceSummary(history);
    Wallet? deleted;
    await tester.pumpWidget(ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
      home:Scaffold(body:Builder(builder:(context)=>TextButton(
        onPressed:()=>showArchivedWallets(context,archived,summary,onRestore:(_)async{},
          onDeletePermanently:(w)async{
            WalletRemovalCheck.fromEntries(w.name,history,0).requirePermanentDeletion();
            deleted=w;
          }),child:const Text('Open archive'))))));
    await tester.tap(find.text('Open archive'));await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('permanent-delete-wallet-a')),findsNothing);
    final button=find.byKey(const ValueKey('permanent-delete-wallet-unused'));
    await tester.ensureVisible(button);
    await tester.tap(button);await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));await tester.pumpAndSettle();
    expect(deleted,isNull);
    await tester.tap(button);await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-permanent-wallet-delete')));await tester.pumpAndSettle();
    expect(deleted?.id,'unused');
    expect(summary.entries.length,3);
    expect(tester.takeException(),isNull);
  });
}
