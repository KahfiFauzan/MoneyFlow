import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/assistant/presentation/assistant_page.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';
import 'package:moneyflow/features/wallets/presentation/wallet_showcase.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('wide wallets show list and activity side by side', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme: AppTheme.light,
      materialThemeBuilder: AppTheme.material, home: Scaffold(body: WalletShowcase(
        wallets: const [
          Wallet(id:'a',name:'BCA saya',type:'Bank',cardPreset:'bca-xpresi',cardStyle:'Indigo'),
          Wallet(id:'b',name:'Maybank',type:'Bank',cardPreset:'maybank',cardStyle:'Yellow'),
        ], summary: FinanceSummary([]), accountName: 'Kahfi Fauzan',
        onAdd: () {}, onRecord: (_) {}, onTransfer: null,
        onRecurring: () {}, onAnalytics: () {}, onDetail: (_) {}))));
    await tester.pumpAndSettle();
    expect(find.text('Dompet & rekening'), findsOneWidget);
    expect(find.text('Kahfi Fauzan'), findsOneWidget);
    expect(find.text('Aktivitas BCA saya'), findsOneWidget);
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    final maybank = find.byKey(const ValueKey('desktop-wallet-b'));
    await tester.ensureVisible(maybank);
    await tester.tap(maybank);
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas Maybank'), findsOneWidget);
    await tester.tap(find.byTooltip('Sembunyikan nominal'));
    await tester.pumpAndSettle();
    expect(find.text('Nominal dan aktivitas disembunyikan.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide assistant exposes separate financial context and working chat', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme: AppTheme.dark,
      materialThemeBuilder: AppTheme.material, home: Scaffold(body: AssistantPage(
        summary: FinanceSummary([]), budget: 1000000, previewMode: true))));
    await tester.pumpAndSettle();
    expect(find.text('Konteks keuangan'), findsOneWidget);
    expect(find.text('Cloudflare AI'), findsOneWidget);
    await tester.tap(find.text('Arus kas bulan ini'));
    await tester.pumpAndSettle();
    expect(find.textContaining('arus kas bersih Rp 0'), findsOneWidget);
    expect(find.text('Konteks keuangan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
