import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/cards/data/card_repository.dart';
import 'package:moneyflow/features/cards/data/nfc_service.dart';
import 'package:moneyflow/features/cards/domain/emoney_card.dart';
import 'package:moneyflow/features/cards/presentation/cards_section.dart';
import 'package:moneyflow/features/cards/presentation/nfc_balance_preview.dart';

class _Cards extends Fake implements CardRepository {
  _Cards(this.card);
  final EmoneyCard card;
  int refreshes=0,adds=0;
  int? savedBalance;
  @override Stream<List<EmoneyCard>> watchCards()=>Stream.value([card]);
  @override Future<EmoneyCard?> findLinkedCard(String fingerprint) async => fingerprint==card.fingerprint ? card : null;
  @override Future<void> refreshNfcBalance({required EmoneyCard card,required NfcBalanceReading reading}) async {
    expect(card.id,this.card.id);
    expect(reading.fingerprint,this.card.fingerprint);
    refreshes++;
    savedBalance=reading.balance;
  }
  @override Future<void> save({String? id,required String name,required String issuer,int? balance,String? fingerprint,bool balanceChanged=true}) async {
    adds++;
    savedBalance=balance;
  }
}

Widget _app(Widget child)=>ShadApp(theme:AppTheme.light,materialThemeBuilder:AppTheme.material,
  home:Scaffold(body:SingleChildScrollView(child:child)));

void main(){
  testWidgets('preview shows signed difference and unknown balance without mutation',(tester)async{
    await tester.pumpWidget(_app(const NfcBalancePreview(issuer:'Mandiri e-money',balance:125000,previousBalance:150000)));
    await tester.pumpAndSettle();
    expect(find.text('Rp 125.000'),findsOneWidget);
    expect(find.text('Rp 150.000'),findsOneWidget);
    expect(find.text('−Rp 25.000'),findsOneWidget);
    await tester.pumpWidget(_app(const NfcBalancePreview(issuer:'Mandiri e-money',balance:0)));
    await tester.pumpAndSettle();
    expect(find.text('Rp 0'),findsOneWidget);
    expect(find.text('Belum diketahui'),findsOneWidget);
  });

  testWidgets('check only does not write; explicit refresh updates the existing card',(tester)async{
    tester.view.physicalSize=const Size(430,950);
    tester.view.devicePixelRatio=1;
    debugDefaultTargetPlatformOverride=TargetPlatform.android;
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final token=List.filled(64,'a').join();
    final cards=_Cards(EmoneyCard(id:'card-1',name:'Kartu tol',issuer:'Mandiri e-money',
      balance:150000,fingerprint:token));
    messenger.setMockMethodCallHandler(NfcService.channel,(call)async=>switch(call.method){
      'status'=>'available',
      'readBalance'=>{'issuer':'Mandiri e-money','fingerprint':token,'balance':125000},
      _=>null,
    });
    addTearDown((){
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      debugDefaultTargetPlatformOverride=null;
      messenger.setMockMethodCallHandler(NfcService.channel,null);
    });
    await tester.pumpWidget(_app(CardsSection(repository:cards)));
    await tester.pumpAndSettle();
    Future<void> scan()async{
      final open=find.text('Cek saldo NFC');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      final button=find.text('Cek saldo via NFC');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Rp 125.000'),findsOneWidget);
    }
    await scan();
    expect(cards.refreshes,0);
    expect(cards.adds,0);
    await tester.tap(find.text('Tutup tanpa menyimpan'));
    await tester.pumpAndSettle();
    expect(cards.refreshes,0);
    expect(cards.adds,0);
    await scan();
    await tester.tap(find.text('Perbarui saldo'));
    await tester.pumpAndSettle();
    expect(cards.refreshes,1);
    expect(cards.adds,0);
    expect(cards.savedBalance,125000);
    expect(tester.takeException(),isNull);
  });
}
