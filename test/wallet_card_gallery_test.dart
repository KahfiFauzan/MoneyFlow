import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/wallet_editor.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('visual gallery selects and saves an Indonesian e-wallet preset', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Wallet? saved;
    await tester.pumpWidget(ShadApp(theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Builder(builder: (context) => Center(child: ShadButton(
        onPressed: () => openWalletEditor(context, onSave: (wallet) async { saved = wallet; }),
        child: const Text('Buka editor')))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka editor'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('E-wallet'));
    await tester.tap(find.text('E-wallet'));
    await tester.pumpAndSettle();
    final goPay = find.byKey(const ValueKey('preset-gopay'));
    await tester.scrollUntilVisible(goPay, 120, scrollable: find.byType(Scrollable).first);
    await tester.tap(goPay);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gopay-Cyan')), findsOneWidget);
    await tester.tap(find.text('Simpan dompet'));
    await tester.pumpAndSettle();
    expect(saved?.cardPreset, 'gopay');
    expect(saved?.type, 'E-wallet');
    expect(saved?.name, 'GoPay');
    expect(tester.takeException(), isNull);
  });
  testWidgets('Maybank search selects yellow design and saves the actual preset', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Wallet? saved;
    await tester.pumpWidget(ShadApp(theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Builder(builder: (context) => Center(child: ShadButton(
        onPressed: () => openWalletEditor(context, onSave: (wallet) async { saved = wallet; }),
        child: const Text('Buka editor')))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka editor'));
    await tester.pumpAndSettle();
    final search = find.text('Cari bank atau provider');
    await tester.scrollUntilVisible(search, 100, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Maybank');
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('preset-maybank'));
    await tester.scrollUntilVisible(card, 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('maybank-Yellow')), findsOneWidget);
    await tester.tap(find.text('Simpan dompet'));
    await tester.pumpAndSettle();
    expect(saved?.name, 'Maybank');
    expect(saved?.cardPreset, 'maybank');
    expect(saved?.cardStyle, 'Yellow');
    expect(tester.takeException(), isNull);
  });

}
