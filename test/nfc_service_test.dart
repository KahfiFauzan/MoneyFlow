import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/cards/data/nfc_service.dart';
import 'package:moneyflow/features/cards/presentation/nfc_intro.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const nfc = NfcService();
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test('native NFC supports status, valid tag and cancellation on $platform', () async {
      debugDefaultTargetPlatformOverride = platform;
      final calls = <String>[];
      final token = List.filled(64,'a').join();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NfcService.channel, (call) async {
          calls.add(call.method);
          return switch (call.method) {
            'status' => 'available',
            'scan' => token,
            _ => null,
          };
        });
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NfcService.channel, null);
      });
      expect(nfc.supportedPlatform, isTrue);
      expect(await nfc.availability(), NfcAvailability.available);
      expect(await nfc.scan(english: true), token);
      await nfc.cancel();
      expect(calls, ['status','scan','cancel']);
    });
  }
  test('read balance validates issuer, amount and fingerprint; missing balance is never zero', () async {
    final token = List.filled(64,'a').join();
    Map<String,dynamic> result(int amount) => {'fingerprint':token,'issuer':'Mandiri e-money','balance':amount};
    expect(NfcBalanceReading.fromNative(result(125000),issuer:'Mandiri e-money').balance,125000);
    expect(NfcBalanceReading.fromNative(result(0),issuer:'Mandiri e-money').balance,0);
    expect(()=>NfcBalanceReading.fromNative(result(-1),issuer:'Mandiri e-money'),throwsStateError);
    expect(()=>NfcBalanceReading.fromNative(result(2000001),issuer:'Mandiri e-money'),throwsStateError);
    expect(()=>NfcBalanceReading.fromNative({'fingerprint':token},issuer:'Mandiri e-money'),throwsStateError);
    expect(()=>NfcBalanceReading.fromNative(result(125000),issuer:'BCA Flazz'),throwsStateError);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(NfcService.channel, (call) async {
        expect(call.method,'readBalance');
        expect(call.arguments['issuer'],'Mandiri e-money');
        return result(125000);
      });
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NfcService.channel,null);
    });
    expect((await nfc.readBalance(issuer:'Mandiri e-money')).balance,125000);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await expectLater(nfc.readBalance(issuer:'BCA Flazz'),throwsUnsupportedError);
  });

  test('Android routes four issuer adapters and never accepts the wrong issuer', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final token = List.filled(64,'b').join();
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(NfcService.channel,null);
    });
    for (final issuer in NfcService.balanceIssuers) {
      expect(nfc.supportsBalance(issuer),isTrue);
      messenger.setMockMethodCallHandler(NfcService.channel,(call) async {
        expect(call.method,'readBalance');
        expect(call.arguments['issuer'],issuer);
        return {'issuer':issuer,'fingerprint':token,'balance':123456};
      });
      expect((await nfc.readBalance(issuer:issuer)).balance,123456);
    }
    expect(nfc.supportsBalance('JakCard'),isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(nfc.supportsBalance('Mandiri e-money'),isTrue);
    expect(nfc.supportsBalance('BCA Flazz'),isFalse);
  });

  test('Android NFC settings are explicit and unavailable on iOS', () async {
    final calls = <String>[];
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(NfcService.channel, (call) async {
      calls.add(call.method);
      return call.method == 'status' ? 'disabled' : null;
    });
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(NfcService.channel, null);
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(await nfc.availability(), NfcAvailability.disabled);
    await nfc.openSettings();
    expect(calls, ['status', 'openSettings']);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await expectLater(nfc.openSettings(), throwsUnsupportedError);
    expect(calls, ['status', 'openSettings']);
  });

  test('transient NFC read errors never produce a balance', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(NfcService.channel, null);
    });
    for (final code in ['TAG_LOST', 'NFC_IO', 'BALANCE_UNSUPPORTED', 'NFC_PERMISSION']) {
      messenger.setMockMethodCallHandler(NfcService.channel, (_) async {
        throw PlatformException(code: code);
      });
      await expectLater(nfc.readBalance(issuer: 'Mandiri e-money'),
        throwsA(isA<PlatformException>().having((e) => e.code, 'code', code)));
    }
  });

  test('malformed native tag is rejected', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(NfcService.channel, (_) async => 'not-a-hash');
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NfcService.channel, null);
    });
    await expectLater(nfc.scan(), throwsStateError);
  });
  testWidgets('Chrome preview does not pretend to scan or read a balance', (tester) async {
    await tester.pumpWidget(ShadApp(theme: AppTheme.dark, materialThemeBuilder: AppTheme.material,
      home: const Scaffold(body: SingleChildScrollView(child: NfcIntro(onScan:null,onAdd:null,preview:true)))));
    await tester.pumpAndSettle();
    expect(find.text('Cek saldo NFC'),findsOneWidget);
    expect(find.text('Preview Chrome · membutuhkan HP fisik'),findsOneWidget);
    expect(find.textContaining('Pembacaan saldo eksperimental'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
