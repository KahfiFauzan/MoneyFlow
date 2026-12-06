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
    expect(find.text('Pindai kartu NFC'),findsOneWidget);
    expect(find.text('Preview Chrome · membutuhkan HP fisik'),findsOneWidget);
    expect(find.textContaining('bukan saldo chip'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
