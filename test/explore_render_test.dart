import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/shared/explore_sheet.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('explore actions lay out on a narrow screen and respond to a mouse', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    bool opened = false;
    await tester.pumpWidget(ShadApp(
      theme: AppTheme.light, materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: Builder(builder: (context) => Center(
        child: ShadButton(onPressed: () => openExploreSheet(context, [
          ExploreAction('Dompet dan kartu e-money', Icons.account_balance_wallet_outlined,
            () => opened = true),
          ExploreAction('Panduan pengguna', Icons.help_outline, () => opened = true,group:ExploreGroup.settings),
        ]), child: const Text('Buka menu')),
      ))),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka menu'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Keuangan'),findsOneWidget);
    expect(find.text('Akun & pengaturan'),findsOneWidget);
    final target = find.text('Panduan pengguna');
    expect(target, findsOneWidget);
    final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    await mouse.moveTo(tester.getCenter(target));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });
}
