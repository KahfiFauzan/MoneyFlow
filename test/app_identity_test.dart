import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/wallets/domain/card_catalog.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';
import 'package:moneyflow/shared/app_identity.dart';
import 'package:moneyflow/shared/fintech_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  test('greeting uses account name and never substitutes the creator', () {
    expect(accountFirstName(null), '');
    expect(accountFirstName('  '), '');
    expect(accountFirstName('  Kahfi Fauzan  '), 'Kahfi');
    expect(accountFirstName('Nadia Sari'), 'Nadia');
    expect(creatorCredit, 'Created by Kahfi Fauzan Habibi');
  });

  test('daily greeting changes with the local calendar day, not each rebuild',(){
    final day=DateTime(2026,12,7,8);
    expect(dailyGreeting(day),dailyGreeting(DateTime(2026,12,7,21)));
    expect(dailyGreeting(day),isNot(dailyGreeting(DateTime(2026,12,8,8))));
    expect(dailyGreeting(day,english:true),isNot(dailyGreeting(day)));
    expect(dailyGreeting(day),isNotEmpty);
  });

  testWidgets('profile, card label and credit are separate at mobile width', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ShadApp(theme: AppTheme.light,
      materialThemeBuilder: AppTheme.material,
      home: Scaffold(body: ListView(padding: const EdgeInsets.all(16), children: [
        const AccountGreeting(displayName: 'Nadia Sari'),
        const SizedBox(height: 12),
        BankCardPreview(name: 'BCA pribadi', style: 'Indigo',
          preset: CardCatalog.byId('bca-xpresi'), compactFace: true, accountName: 'Nadia Sari'),
        const CreatorCredit(),
        const NavyAtmosphere(radius: 16, child: FrostedSurface(navy: true,
          padding: EdgeInsets.all(12), child: Text('Panel'))),
      ]))));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Nadia'), findsOneWidget);
    expect(find.text('Nadia Sari'), findsOneWidget);
    expect(find.text('NADIA SARI'), findsNothing);
    expect(find.text(creatorCredit), findsOneWidget);
    expect(find.text('KAHFI'), findsNothing);
    expect(find.byType(FrostedSurface), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing); // Default glass must not incur a blur pass.
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
