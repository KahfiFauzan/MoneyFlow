import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moneyflow/shared/brand_logo.dart';
import 'package:moneyflow/features/wallets/domain/card_catalog.dart';
import 'package:moneyflow/features/wallets/presentation/bank_card_preview.dart';
import 'package:moneyflow/features/wallets/presentation/card_finish.dart';

double contrast(Color a, Color b) {
  final l1 = a.computeLuminance(), l2 = b.computeLuminance();
  return (math.max(l1,l2)+.05)/(math.min(l1,l2)+.05);
}

void main() {
  test('all preset and finish combinations keep readable base text', () {
    for (final preset in CardCatalog.presets) {
      for (final style in CardCatalog.styles) {
        final material = CardFinish.resolve(preset, style);
        expect(contrast(material.base, material.foreground), greaterThanOrEqualTo(4.5),
          reason: '${preset.id}: $style');
      }
    }
    final bni = CardCatalog.byId('bni')!;
    expect(CardFinish.resolve(bni,bni.finish).base, const Color(0xFFF1EDE4));
    expect(CardFinish.resolve(bni,'Gold').metallic,isTrue);
    expect(CardFinish.resolve(bni,'Black').foreground,Colors.white);
  });

  testWidgets('priority cards share a responsive artboard and hide amounts', (tester) async {
    for (final id in ['bca-xpresi','mandiri-gold','bni','bri-britama','bsi',
      'bri-tokopedia','shopeepay','gopay','dana','ovo','maybank','superbank','cash']) {
      final preset = CardCatalog.byId(id)!;
      for (final width in [140.0, 320.0]) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
          child: SizedBox(width: width, child: BankCardPreview(
            name: 'Dompet saya', preset: preset, type: preset.walletType,
            style: preset.finish, balance: 123456789, hideBalance: true, artOffset: 7)),
        ))));
        await tester.pumpAndSettle();
        final mark=tester.widget<BrandLogo>(find.byType(BrandLogo));
        expect(mark.label,preset.issuer);
        if(id=='cash'){
          expect(find.text(preset.issuer),findsOneWidget);
          expect(mark.asset,isNull);
        }else{
          expect(mark.asset,isNotNull,reason:id);
          expect(find.byType(SvgPicture),findsOneWidget,reason:id);
          expect(find.byKey(ValueKey('brand-logo-${mark.asset}')),findsOneWidget);
          expect(find.text(preset.issuer),findsNothing,reason:'Use vector artwork, not text');
          if(id=='superbank'){
            expect(find.text('superbank'),findsOneWidget);
            expect(tester.widget<SvgPicture>(find.byType(SvgPicture)).colorFilter,isNull);
          }
        }
        expect(find.text('••••••••'), findsOneWidget);
        expect(find.textContaining('123.456.789'), findsNothing);
        final size = tester.getSize(find.byType(BankCardPreview));
        expect(size.width / size.height, closeTo(320 / 202,.01));
        expect(tester.takeException(), isNull, reason: '$id @ $width');
      }
    }
  });
}
