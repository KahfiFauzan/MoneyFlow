import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/cards/data/card_repository.dart';
import 'package:moneyflow/features/cards/data/nfc_service.dart';
import 'package:moneyflow/features/cards/domain/emoney_card.dart';
import 'package:moneyflow/features/cards/presentation/cards_section.dart';
import 'package:moneyflow/features/cards/presentation/nfc_balance_preview.dart';
import 'package:moneyflow/features/cards/presentation/emoney_card_face.dart';
import 'package:moneyflow/features/cards/presentation/nfc_motion.dart';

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
    int readCalls=0;
    messenger.setMockMethodCallHandler(NfcService.channel,(call)async{
      if(call.method=='readBalance'){
        expect(call.arguments['issuer'],'Mandiri e-money');
        readCalls++;
        return {'issuer':'Mandiri e-money','fingerprint':token,'balance':125000};
      }
      return call.method=='status'?'available':null;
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
      // Opening the selected issuer starts reading without a second tap.
      expect(find.text('Rp 125.000'),findsOneWidget);
      expect(find.text('Saldo terbaca · kartu boleh diangkat'),findsOneWidget);
    }
    expect(find.byKey(const ValueKey('saved-nfc-card-card-1')),findsOneWidget);
    await scan();
    expect(readCalls,1);
    expect(cards.refreshes,0);
    expect(cards.adds,0);
    await tester.tap(find.text('Tutup tanpa menyimpan'));
    await tester.pumpAndSettle();
    expect(cards.refreshes,0);
    expect(cards.adds,0);
    await scan();
    await tester.tap(find.text('Perbarui saldo'));
    await tester.pumpAndSettle();
    expect(readCalls,2);
    expect(cards.refreshes,1);
    expect(cards.adds,0);
    expect(cards.savedBalance,125000);
    expect(tester.takeException(),isNull);
  });

  testWidgets('issuer carousel selects Flazz and begins the matching NFC session in one tap',(tester)async{
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    debugDefaultTargetPlatformOverride=TargetPlatform.android;
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final token=List.filled(64,'b').join();
    final cards=_Cards(EmoneyCard(id:'flazz-1',name:'Kartu harian',issuer:'BCA Flazz',balance:90000,fingerprint:token));
    final calls=<String>[];
    messenger.setMockMethodCallHandler(NfcService.channel,(call)async{
      if(call.method=='status') return 'available';
      if(call.method=='readBalance'){
        calls.add(call.arguments['issuer'] as String);
        return {'issuer':'BCA Flazz','fingerprint':token,'balance':123000};
      }
      return null;
    });
    addTearDown((){
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      debugDefaultTargetPlatformOverride=null;
      messenger.setMockMethodCallHandler(NfcService.channel,null);
    });
    await tester.pumpWidget(_app(CardsSection(repository:cards)));
    await tester.pumpAndSettle();
    expect(EmoneyCardDesign.preset('BCA Flazz').id,'flazz');
    await tester.tap(find.byTooltip('Kartu berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('BCA Flazz'),findsWidgets);
    expect(calls,isEmpty);
    await tester.tap(find.text('Cek saldo NFC'));
    await tester.pumpAndSettle();
    expect(calls,['BCA Flazz']);
    expect(find.text('Rp 123.000'),findsOneWidget);
    expect(cards.refreshes,0);
    expect(cards.adds,0);
    await tester.ensureVisible(find.text('Tutup tanpa menyimpan'));
    await tester.tap(find.text('Tutup tanpa menyimpan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
  });

  testWidgets('NFC motion follows pending scan and validated success, not a timer',(tester)async{
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    debugDefaultTargetPlatformOverride=TargetPlatform.android;
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final token=List.filled(64,'c').join();
    final cards=_Cards(EmoneyCard(id:'motion-1',name:'Kartu tol',issuer:'Mandiri e-money',balance:80000,fingerprint:token));
    final pending=Completer<Map<String,Object>>();
    messenger.setMockMethodCallHandler(NfcService.channel,(call)async{
      if(call.method=='status') return 'available';
      if(call.method=='readBalance') return pending.future;
      return null;
    });
    addTearDown((){
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      debugDefaultTargetPlatformOverride=null;
      messenger.setMockMethodCallHandler(NfcService.channel,null);
    });
    await tester.pumpWidget(_app(CardsSection(repository:cards)));
    await tester.pumpAndSettle();
    expect(find.byType(NfcAmbientStage),findsOneWidget);
    await tester.ensureVisible(find.text('Cek saldo NFC'));
    await tester.tap(find.text('Cek saldo NFC'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(find.byKey(const ValueKey('nfc-active-motion')),findsOneWidget);
    expect(find.byKey(const ValueKey('nfc-success-motion')),findsNothing);
    await tester.pump(const Duration(seconds:2));
    expect(find.byKey(const ValueKey('nfc-active-motion')),findsOneWidget);
    expect(cards.refreshes,0);
    pending.complete({'issuer':'Mandiri e-money','fingerprint':token,'balance':83000});
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nfc-active-motion')),findsNothing);
    expect(find.byKey(const ValueKey('nfc-success-motion')),findsOneWidget);
    expect(find.text('Rp 83.000'),findsOneWidget);
    expect(cards.refreshes,0);
    await tester.tap(find.text('Tutup tanpa menyimpan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
  });
}
