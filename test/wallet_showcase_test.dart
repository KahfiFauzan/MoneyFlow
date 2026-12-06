import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/preview_main.dart';

void main() {
  testWidgets('preview wallet selection changes activity and preserves hidden amounts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PreviewApp());
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas BCA'), findsOneWidget);
    await tester.tap(find.byTooltip('Dompet berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas Mandiri'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wallet-card-mandiri')));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat dompet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas Mandiri'), findsOneWidget);
    final sheet = tester.widget<DraggableScrollableSheet>(find.byType(DraggableScrollableSheet));
    final before = sheet.controller!.size;
    await tester.tap(find.bySemanticsLabel('Perluas atau perkecil panel aktivitas'));
    await tester.pumpAndSettle();
    expect(sheet.controller!.size, greaterThan(before));
    await tester.tap(find.bySemanticsLabel('Perluas atau perkecil panel aktivitas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sembunyikan nominal'));
    await tester.pumpAndSettle();
    expect(find.text('Nominal dan aktivitas disembunyikan.'), findsOneWidget);
    await tester.tap(find.byTooltip('Pilih dompet'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Maybank');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pick-wallet-maybank')));
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas Maybank'), findsOneWidget);
    expect(find.text('Nominal dan aktivitas disembunyikan.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
