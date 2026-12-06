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
    await tester.tap(find.byTooltip('Sembunyikan nominal'));
    await tester.pumpAndSettle();
    expect(find.text('Nominal dan aktivitas disembunyikan.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
